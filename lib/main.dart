import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TodoPage(),
    );
  }
}

// -------------------------
// Model
// -------------------------
class Todo {
  String title;
  bool done;
  Todo(this.title, this.done);
}

// -------------------------
// Page
// -------------------------
class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final List<Todo> todos = [];
  final TextEditingController controller = TextEditingController();

  // add task
  void addTodo() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      todos.add(Todo(text, false));
      controller.clear();
    });
  }

  // delete task
  void removeTodo(int index) {
    setState(() => todos.removeAt(index));
  }

  // mark done/undone
  void toggleDone(int index) {
    setState(() => todos[index].done = !todos[index].done);
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // -------------------------
  // Details popup (Dialog)
  // -------------------------
  void showDetailsDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color.fromARGB(255, 71, 102, 138),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Project Details",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),

                const Text(
                  "• Flutter + Dart Todo App\n"
                  "• Features: add / complete / delete tasks\n"
                  "• UI: banner + capsule task cards\n"
                  "• Storage: in-memory (simple MVP demo)",
                  style: TextStyle(color: Colors.white70, height: 1.35),
                ),

                const SizedBox(height: 14),

                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => Navigator.pop(ctx),
                    child: const Text(
                      "Close",
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0F1220),
      appBar: AppBar(
        backgroundColor: const Color(0xff0F1220),
        elevation: 0,
        title: const Text(
          "My Todo",
          style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white),
        ),

        // NEW: top right button
        actions: [
          TextButton(
            onPressed: showDetailsDialog,
            child: const Text(
              "Details",
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildBanner(),
          _buildInputBar(),
          _buildTodoList(),
        ],
      ),
    );
  }

  // -------------------------
  // UI parts
  // -------------------------

  Widget _buildBanner() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.asset(
          "assets/banner.png",
          height: 400,
          width: double.infinity,
          //fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xff171A2B),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  hintText: "write task here...",
                  hintStyle: TextStyle(color: Colors.white54),
                  border: InputBorder.none,
                ),
                onSubmitted: (_) => addTodo(),
              ),
            ),
            const SizedBox(width: 6),
            InkWell(
              onTap: addTodo,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: const Color(0xff5B7CFF),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.add, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodoList() {
    return Expanded(
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
        itemCount: todos.length,
        itemBuilder: (context, index) => _buildTodoCard(index),
      ),
    );
  }

  Widget _buildTodoCard(int index) {
    final todo = todos[index];

    final Color bg = todo.done ? const Color(0xff1D2B22) : const Color(0xff1A1E33);
    final Color side = todo.done ? const Color(0xff39D98A) : const Color(0xffFFB800);

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
              blurRadius: 18,
              offset: Offset(0, 8),
              color: Color(0x22000000),
            ),
          ],
        ),
        child: Row(
          children: [
            // left accent
            Container(
              width: 8,
              height: 68,
              decoration: BoxDecoration(
                color: side,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(22),
                  bottomLeft: Radius.circular(22),
                ),
              ),
            ),
            const SizedBox(width: 10),

            // tap to toggle done
            Expanded(
              child: InkWell(
                onTap: () => toggleDone(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      _buildDoneBox(todo.done),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          todo.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            decoration: todo.done ? TextDecoration.lineThrough : null,
                            decorationColor: Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // delete button
            IconButton(
              onPressed: () => removeTodo(index),
              icon: const Icon(Icons.delete_outline, color: Colors.white70),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoneBox(bool done) {
    return Container(
      width: 26,
      height: 26,
      decoration: BoxDecoration(
        color: done ? const Color(0xff39D98A) : const Color(0xff2A2F4A),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: Colors.white12),
      ),
      child: Icon(
        done ? Icons.check : Icons.circle_outlined,
        size: 18,
        color: done ? Colors.black : Colors.white38,
      ),
    );
  }
}
