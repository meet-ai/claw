// ==================== CLI 入口：query / index / 输出 ====================

package kbsearch

import java.nio.file.{Path, Paths}

object KbSearch:
  val defaultKbPath = "workspace/kb"
  val defaultMaxResults = 5
  val defaultIndexName = "kb.fts5.db"

  def main(args: Array[String]): Unit =
    parse(args) match
      case Left(err) =>
        System.err.println(err)
        System.exit(1)
      case Right(cmd) =>
        run(cmd) match
          case Left(err) =>
            System.err.println(err)
            System.exit(1)
          case Right(_) =>

  sealed trait Command
  case class Search(query: String, maxResults: Int, kbPath: Path) extends Command
  case class Index(kbPath: Path, outDb: Path) extends Command

  def parse(args: Array[String]): Either[String, Command] =
    val list = args.toList
    list match
      case "index" :: Nil =>
        Right(Index(Paths.get(defaultKbPath).toAbsolutePath, Paths.get(defaultKbPath, defaultIndexName).toAbsolutePath))
      case "index" :: "--kb" :: kb :: Nil =>
        Right(Index(Paths.get(kb).toAbsolutePath, Paths.get(kb, defaultIndexName).toAbsolutePath))
      case "index" :: "--kb" :: kb :: "--out" :: out :: Nil =>
        Right(Index(Paths.get(kb).toAbsolutePath, Paths.get(out).toAbsolutePath))
      case q :: Nil if q.nonEmpty =>
        Right(Search(q, defaultMaxResults, Paths.get(defaultKbPath).toAbsolutePath))
      case q :: "--max" :: n :: Nil if q.nonEmpty =>
        n.toIntOption match
          case Some(m) if m > 0 => Right(Search(q, m, Paths.get(defaultKbPath).toAbsolutePath))
          case _ => Left("max_results 须为正整数")
      case q :: "--kb" :: kb :: Nil if q.nonEmpty =>
        Right(Search(q, defaultMaxResults, Paths.get(kb).toAbsolutePath))
      case q :: "--max" :: n :: "--kb" :: kb :: Nil if q.nonEmpty =>
        n.toIntOption match
          case Some(m) if m > 0 => Right(Search(q, m, Paths.get(kb).toAbsolutePath))
          case _ => Left("max_results 须为正整数")
      case _ =>
        Left("用法: kb_search <query> [--max N] [--kb PATH]  |  kb_search index [--kb PATH] [--out DB]")

  def run(cmd: Command): Either[String, Unit] = cmd match
    case Index(kbPath, dbPath) =>
      Fts5Index.indexDir(dbPath, kbPath).map { _ =>
        println("索引完成: " + dbPath)
      }
    case Search(query, maxResults, kbPath) =>
      val dbPath = kbPath.resolve(defaultIndexName)
      Fts5Index.search(dbPath, query, maxResults).map { hits =>
        if hits.isEmpty then println("无结果")
        else
          hits.foreach { h =>
            println("---")
            println("source: " + h.source)
            println("score: " + h.score)
            println("snippet: " + h.snippet)
          }
          println("---")
      }
