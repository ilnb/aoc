import std/[os, strutils]

proc targetDir(): string =
  let arg = paramStr(paramCount())
  if arg.allCharsInSet(Digits):
    if dirExists("Day " & arg):
      return "Day " & arg
    elif dirExists("../Day " & arg):
      return "../Day " & arg
    else:
      quit("Error: 'Day " & arg & "' directory does not exist.")
  elif fileExists("main.nim"):
    return "."
  else:
    quit("Error: No main.nim found here. Usage: nim run [day_number]")

task run, "Build and run":
  withDir(targetDir()):
    exec "nim c -r -d:release -o:bin/main main.nim"

task build, "Build":
  withDir(targetDir()):
    exec "nim c -d:release -o:bin/main main.nim"
