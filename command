import tkinter as tk

class Document:
    def __init__(self):
        self.text, self.clipboard, self.italic = "", "", False

class Command:
    def __init__(self, doc: Document):
        self.doc = doc

    def save_backup(self):
        self.backup = (self.doc.text, self.doc.clipboard, self.doc.italic)

    def undo(self):
        self.doc.text, self.doc.clipboard, self.doc.italic = self.backup

class TypeText(Command):
    def __init__(self, doc, text):
        super().__init__(doc)
        self.new_text = text

    def execute(self):
        self.save_backup()
        self.doc.text += self.new_text

class Copy(Command):
    def execute(self):
        self.save_backup()
        self.doc.clipboard = self.doc.text

class Cut(Command):
    def execute(self):
        self.save_backup()
        self.doc.clipboard = self.doc.text
        self.doc.text = ""

class Paste(Command):
    def execute(self):
        self.save_backup()
        self.doc.text += self.doc.clipboard

class Italic(Command):
    def execute(self):
        self.save_backup()
        self.doc.italic = not self.doc.italic

class AppLogic:
    def __init__(self):
        self.history = []

    def execute_command(self, command: Command):
        command.execute()
        self.history.append(command)

    def undo(self):
        if self.history:
            self.history.pop().undo()

class NotepadGUI:
    def __init__(self, root):
        self.doc = Document()
        self.logic = AppLogic()

        root.title("Блокнот (Патерн Команда)")
        root.geometry("450x300")
        root.configure(bg="#f0f0f0")

        # Елементи екрану
        self.lbl_text = tk.Label(root, text="", font=("Arial", 16), bg="#f0f0f0")
        self.lbl_text.pack(pady=20)

        # Поле вводу для друку нового тексту
        self.entry = tk.Entry(root, font=("Arial", 12), width=30)
        self.entry.pack(pady=5)

        # Панель з кнопками
        btn_frame = tk.Frame(root, bg="#f0f0f0")
        btn_frame.pack(pady=10)

        # кнопки і прив'язка до них  об'єктів команд
        tk.Button(btn_frame, text="Друк", command=self.cmd_type).pack(side=tk.LEFT, padx=2)
        tk.Button(btn_frame, text="Курсив", command=lambda: self.run_cmd(Italic(self.doc))).pack(side=tk.LEFT, padx=2)
        tk.Button(btn_frame, text="Копіювати", command=lambda: self.run_cmd(Copy(self.doc))).pack(side=tk.LEFT, padx=2)
        tk.Button(btn_frame, text="Вирізати", command=lambda: self.run_cmd(Cut(self.doc))).pack(side=tk.LEFT, padx=2)
        tk.Button(btn_frame, text="Вставити", command=lambda: self.run_cmd(Paste(self.doc))).pack(side=tk.LEFT, padx=2)

        tk.Button(root, text="СКАСУВАТИ (Undo)", command=self.undo_action, bg="#ffcccc",
                  font=("Arial", 10, "bold")).pack(pady=15)

        # Відображення буфера обміну
        self.lbl_clip = tk.Label(root, text="Буфер: []", fg="gray", bg="#f0f0f0")
        self.lbl_clip.pack(side=tk.BOTTOM, pady=5)

    def cmd_type(self):
        # Окрема функція для кнопки Друк через те що треба взяти текст з поля вводу
        text = self.entry.get()
        if text:
            self.run_cmd(TypeText(self.doc, text))
            self.entry.delete(0, tk.END)  # Очищення поля вводу

    def run_cmd(self, command):
        # Передаємо команду в історію і оновлюємо екран
        self.logic.execute_command(command)
        self.update_ui()

    def undo_action(self):
        # Відкат дії і оновлення екрану
        self.logic.undo()
        self.update_ui()

    def update_ui(self):
        # Перевірка чи треба малювати курсив
        font_style = "italic" if self.doc.italic else "normal"
        self.lbl_text.config(text=self.doc.text, font=("Arial", 16, font_style))

        # показ буферу
        self.lbl_clip.config(text=f"Буфер: [{self.doc.clipboard}]")

if __name__ == "__main__":
    window = tk.Tk()
    app = NotepadGUI(window)
    window.mainloop()
