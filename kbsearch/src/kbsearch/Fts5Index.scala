// ==================== FTS5 索引：建表与检索 ====================

package kbsearch

import java.nio.file.{Files, Path, Paths}
import java.sql.{Connection, DriverManager, PreparedStatement, ResultSet}
import scala.util.Using
import scala.jdk.CollectionConverters.*

object Fts5Index:

  val tableName = "kb_fts"
  val defaultMaxSnippetTokens = 16

  def indexDir(dbPath: Path, kbPath: Path): Either[String, Unit] =
    if !Files.isDirectory(kbPath) then
      return Left("kb_path 不是目录: " + kbPath)
    val mdFiles = Files.walk(kbPath).iterator().asScala
      .filter(p => Files.isRegularFile(p) && p.toString.endsWith(".md"))
      .toVector
    if mdFiles.isEmpty then
      return Left("未找到 .md 文件: " + kbPath)
    Using.Manager { use =>
      val conn = use(DriverManager.getConnection("jdbc:sqlite:" + dbPath.toAbsolutePath))
      initSchema(conn)
      val ps = use(conn.prepareStatement(
        s"INSERT OR REPLACE INTO $tableName (path, title, content) VALUES (?, ?, ?)"
      ))
      for p <- mdFiles do
        val pathStr = kbPath.relativize(p).toString
        val (title, content) = readMd(p)
        ps.setString(1, pathStr)
        ps.setString(2, title)
        ps.setString(3, content)
        ps.executeUpdate()
    }.toEither.left.map(_.getMessage).map(_ => ())

  def initSchema(conn: Connection): Unit =
    val st = conn.createStatement()
    st.execute(
      s"""CREATE VIRTUAL TABLE IF NOT EXISTS $tableName
         | USING fts5(path, title, content, tokenize='porter unicode61')""".stripMargin
    )
    st.close()

  def readMd(p: Path): (String, String) =
    val raw = Files.readString(p)
    val firstLine = raw.linesIterator.take(1).toList.headOption.getOrElse("")
    val title = if firstLine.startsWith("#") then firstLine.dropWhile(_ == '#').trim else firstLine.take(80)
    (title, raw)

  def search(
    dbPath: Path,
    query: String,
    maxResults: Int,
    snippetTokens: Int = defaultMaxSnippetTokens
  ): Either[String, Vector[SearchHit]] =
    if query.isBlank then return Left("query 为空")
    if !Files.exists(dbPath) then return Left("索引未就绪，请先对 kb_path 建索引")
    val q = sanitizeQuery(query)
    Using.Manager { use =>
      val conn = use(DriverManager.getConnection("jdbc:sqlite:" + dbPath.toAbsolutePath))
      val sql =
        s"""SELECT path, title,
           | snippet($tableName, 2, '', '', '...', $snippetTokens) AS snip,
           | bm25($tableName) AS rank
           | FROM $tableName WHERE $tableName MATCH ?
           | ORDER BY rank LIMIT ?""".stripMargin
      val ps = use(conn.prepareStatement(sql))
      ps.setString(1, q)
      ps.setInt(2, maxResults)
      val rs = use(ps.executeQuery())
      val buf = Vector.newBuilder[SearchHit]
      while rs.next() do
        buf += SearchHit(
          source = Option(rs.getString(1)).getOrElse(""),
          title = Option(rs.getString(2)).getOrElse(""),
          snippet = Option(rs.getString(3)).getOrElse(""),
          score = rs.getDouble(4)
        )
      buf.result()
    }.toEither.left.map(_.getMessage)

  /** 避免 FTS5 语法字符破坏；仅做最小转义：双引号包裹短语。 */
  def sanitizeQuery(q: String): String =
    val t = q.trim
    if t.isEmpty then ""
    else if t.contains(' ') && !t.startsWith("\"") then "\"" + t + "\""
    else t

  case class SearchHit(source: String, title: String, snippet: String, score: Double)
