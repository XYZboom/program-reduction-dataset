import com.github.xyzboom.codesmith.ir.IrProgram
import com.github.xyzboom.codesmith.ir.Language
import com.github.xyzboom.codesmith.ir.setMajorLanguage
import com.github.xyzboom.codesmith.printer.IrProgramPrinter
import com.github.xyzboom.codesmith.serde.gson
import java.io.File

fun main(args: Array<String>) {
    val lang = when (args[0]) {
        "kotlin" -> Language.KOTLIN
        "groovy" -> Language.GROOVY4
        "scala" -> Language.SCALA
        else -> error("unknown language: ${args[0]}")
    }
    val program = File(args[1]).reader().use { gson.fromJson(it, IrProgram::class.java) }
    if (lang == Language.GROOVY4) {
        program.setMajorLanguage(Language.GROOVY4)
    }
    val printer = IrProgramPrinter(majorLanguage = lang)
    val outDir = File(args[2])
    printer.saveFileMap(printer.print(program), outDir.path)
}
