\# 📦 ProjectDumper



A simple, clean, and developer-friendly Windows batch tool for generating a complete text dump of a project directory.



`ProjectDumper` scans your project, collects readable source-code files, ignores unnecessary folders and binary files, and appends a clean project tree at the end of the output file.

It is useful when you want to share your project structure and source code with AI tools, teammates, reviewers, or for documentation purposes.



\---



\## ✨ Features



\* 📄 Dumps readable file contents into a single `.txt` file

\* 🌳 Adds the full project tree at the end of the same file

\* 🧹 Automatically ignores common junk folders

\* 🚫 Skips binary files such as images, videos, archives, executables, fonts, PDFs, and Office files

\* 🪟 Works on Windows using a `.bat` file

\* ⚡ No installation required

\* 🧠 Helpful for AI-assisted code review and project analysis

\* 🔧 Easy to customize ignored folders, ignored files, and skipped extensions



\---



\## 📌 What It Does



ProjectDumper creates an output file named:



```txt

project\_dump.txt

```



Inside that file, you will get:



```txt

====================================================================================================

PROJECT DUMP

ROOT: D:\\Your\\Project\\Path

====================================================================================================



====================================================================================================

FILE: app\\main.py

====================================================================================================



<file content here>





====================================================================================================

FILE: app\\services.py

====================================================================================================



<file content here>





====================================================================================================

PROJECT TREE

====================================================================================================



|-- app

&#x20;   |-- main.py

&#x20;   |-- services.py

|-- README.md

|-- requirements.txt

```



\---



\## 🚀 Usage



\### 1. Put the batch file in your project folder



Place the `.bat` file inside the root folder of your project.



Example:



```txt

my-project

|-- app

|-- requirements.txt

|-- README.md

|-- dump\_project.bat

```



Then run:



```bat

dump\_project.bat

```



The tool will scan the current folder and generate:



```txt

project\_dump.txt

```



\---



\### 2. Run it with a custom project path



You can also pass a project path manually:



```bat

dump\_project.bat "D:\\coding projects\\Daneshjob\\Daneshjob\\backend\\src"

```



The output file will still be created in the folder where you run the batch file.



\---



\## 📂 Default Ignored Folders



ProjectDumper ignores common folders that usually contain dependencies, cache files, virtual environments, build outputs, or editor settings.



Default ignored folders:



```txt

.git

\_\_pycache\_\_

pycache

venv

.venv

env

node\_modules

.idea

.vscode

dist

build

.pytest\_cache

.next

Lib

Include

Scripts

site-packages

dist-info

etc

```



This keeps the output clean, small, and focused on your actual source code.



\---



\## 🚫 Default Ignored Files



Some files are ignored by default to avoid dumping generated output files, environment variables, or the tool itself.



Default ignored files:



```txt

project\_dump.txt

tree.txt

tree\_gen.bat

dump\_project.bat

.env

.env.local

```



\---



\## 🧱 Skipped Binary Extensions



ProjectDumper skips binary and non-source-code files such as:



```txt

.png

.jpg

.jpeg

.gif

.webp

.ico

.pdf

.zip

.rar

.7z

.exe

.dll

.pyd

.pyc

.db

.sqlite

.mp4

.mp3

.wav

.ttf

.woff

.woff2

.otf

.xlsx

.xls

.docx

.pptx

```



This prevents unreadable binary content from being written into your text dump.



\---



\## 🛠️ Customization



You can customize the tool by editing these sections inside the `.bat` file.



\### Ignore more folders



Find this line:



```powershell

$excludedDirs = @('.git','\_\_pycache\_\_','pycache','venv','.venv','env','node\_modules','.idea','.vscode','dist','build','.pytest\_cache','.next','Lib','Include','Scripts','site-packages','dist-info','etc');

```



Add any folder you want to exclude:



```powershell

$excludedDirs = @('.git','\_\_pycache\_\_','node\_modules','logs','uploads');

```



\---



\### Ignore more files



Find this line:



```powershell

$excludedFiles = @($env:OUT,'tree.txt','tree\_gen.bat','dump\_project.bat','.env','.env.local');

```



Add files you do not want in the dump:



```powershell

$excludedFiles = @($env:OUT,'secret.txt','local\_settings.py','.env');

```



\---



\### Skip more file types



Find this line:



```powershell

$binaryExt = @('.png','.jpg','.jpeg','.gif','.webp','.ico','.pdf','.zip','.rar','.7z','.exe','.dll','.pyd','.pyc','.db','.sqlite','.mp4','.mp3','.wav','.ttf','.woff','.woff2','.otf','.xlsx','.xls','.docx','.pptx');

```



Add any extension you want to skip:



```powershell

$binaryExt = @('.png','.jpg','.pdf','.log','.lock');

```



\---



\## 💡 Why Use ProjectDumper?



ProjectDumper is especially useful when you need to send your codebase to tools that work better with a single text file.



Common use cases:



\* Sharing project context with AI assistants

\* Preparing code for review

\* Debugging with a complete project snapshot

\* Creating quick documentation

\* Sending code structure to teammates

\* Keeping a readable archive of a project version



Instead of manually copying files one by one, ProjectDumper gives you a clean and organized text representation of your project.



\---



\## 🧪 Example Workflow



```bat

cd "D:\\coding projects\\MyProject"

dump\_project.bat

```



Then open:



```txt

project\_dump.txt

```



You can now copy the content, upload it, archive it, or share it.



\---



\## 📁 Recommended Repository Structure



```txt

ProjectDumper

|-- dump\_project.bat

|-- README.md

|-- LICENSE

```



\---



\## ⚠️ Important Notes



ProjectDumper is designed for source-code files and readable text files.



Before sharing the generated `project\_dump.txt`, always check that it does not contain:



\* API keys

\* Passwords

\* Private tokens

\* Database credentials

\* Personal information

\* Production secrets

\* Sensitive business logic



Although `.env` and `.env.local` are ignored by default, you should still review the output before sending it anywhere.



\---



\## 🧩 Requirements



ProjectDumper requires:



\* Windows

\* Command Prompt

\* PowerShell



No Python, Node.js, or external packages are required.



\---



\## 🧭 Roadmap



Possible future improvements:



\* Add config file support

\* Add custom output filename option

\* Add include-only file extension mode

\* Add file size limits

\* Add better tree formatting

\* Add GitHub Actions release packaging

\* Add Linux/macOS shell version



\---



\## 🤝 Contributing



Contributions are welcome.



You can help by:



\* Reporting bugs

\* Suggesting improvements

\* Improving ignored file/folder defaults

\* Adding new features

\* Improving documentation



\---



\## 📜 License



This project does not include a license yet.



If you want others to use, modify, and share this project freely, consider adding an open-source license such as MIT.



\---



\## ⭐ Support



If this tool helps you, consider giving the repository a star.



It helps the project grow and makes it easier for other developers to find it.



\---



\## 📦 ProjectDumper



Clean project snapshots.

Readable source dumps.

One command.



