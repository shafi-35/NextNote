import 'package:flutter/material.dart';
import 'package:next_note/auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {

  final supabase = Supabase.instance.client;
  late final Stream<List<Map<String, dynamic>>> _notesStream;

  @override
  void initState() {
    super.initState();
    final uid = supabase.auth.currentUser!.id; 
    _notesStream = supabase.from("notes") 
    .stream(primaryKey: ["id"])
    .eq("uid", uid)
    .order("created_at");
  }

  Future<void> _addNoteDialog() async{
    final controller = TextEditingController();

    await showDialog(context: context, builder: (context) =>
    SimpleDialog(
      title: Text("Add a note"),
      contentPadding: EdgeInsets.all(16),
      children: [
        TextFormField(
          controller: controller,
          autocorrect: true,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => Navigator.pop(context, controller.text),
          decoration: InputDecoration(
              labelText: "Type your note...",
              border: OutlineInputBorder()
          ),
        ), 
        const SizedBox(height: 12,), 
        FilledButton(onPressed: () => Navigator.pop(context, controller.text),
            child: Text("Save"))
      ],

    )
    ).then((onValue)async{
      final body = (onValue as String?)?.trim();
      if(body == null || body.isEmpty) return;;
      await supabase.from("notes").insert({
        "body": body,
        "uid": supabase.auth.currentUser!.id
      });
    });
  }

  Future<void> _editNoteDialog(Map<String, dynamic> note) async{
    final controller = TextEditingController(
      text: note["body"] as String ?? ""
    );

    await showDialog(context: context, builder: (context) =>
        SimpleDialog(
          title: Text("Edit a note"),
          contentPadding: EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: controller,
              autocorrect: true,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => Navigator.pop(context, controller.text),
              decoration: InputDecoration(
                  labelText: "Type your note...",
                  border: OutlineInputBorder()
              ),
            ),
            const SizedBox(height: 12,),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                FilledButton(onPressed: () => Navigator.pop(context),
                    child: Text("Cancel")),
                FilledButton(onPressed: () => Navigator.pop(context, controller.text),
                    child: Text("Save")),
              ],
            )

          ],

        )
    ).then((onValue)async{
      final body = (onValue as String?)?.trim();
      if(body == null || body.isEmpty) return;;
      await supabase.from("notes").update({
        "body": body,

      }).eq("id", note["id"]);
    });
  }

  Future<void> _deleteNoteDialog(Map<String, dynamic> note) async{

    final confirmed = await showDialog<bool>(context: context, builder: (context) =>
        AlertDialog(
          title: Text("Delete a note"), 
          content: Text("Are you sure you want to delete this note"),

          actions: [

                TextButton(onPressed: () => Navigator.pop(context, false),
                    child: Text("Cancel")),
                FilledButton(onPressed: () => Navigator.pop(context, true),
                    child: Text("Delete")),


          ],

        )
    );
    if(confirmed != true) return;
    await supabase.from("notes").delete().eq("id", note["id"]);
  }

  Future<void> _logout() async{
    await supabase.auth.signOut();
    if(!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder:
    (_) => AuthPage()), (route) => false); 
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("My Notes"),
      actions: [
        IconButton(onPressed: _logout, icon: Icon(Icons.logout))
      ],),
      body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _notesStream,
          builder: (context, snapshot){
            if(snapshot.hasError) {
              return Center(child: Padding(padding: EdgeInsets.all(16),
                child: Text("Error ${snapshot.error}"),
              ),);
            }
            if(!snapshot.hasData){
              return const Center(child: CircularProgressIndicator(),);
            }

            final notes = snapshot.data!;
            if(notes.isEmpty){
              return const Center(
                child: Text("No notes assed, Please add notes."),
              );
            }

            return ListView.separated(itemBuilder: (context, index){
              final note = notes[index]; 
              return ListTile(
                title: Text(note["body"]), 
                subtitle: Text(note["created_at"].toString()),
                trailing: Wrap(spacing: 8, 
                children: [
                  IconButton(onPressed: ()=> _editNoteDialog(note), 
                      icon: Icon(Icons.edit)),
                  IconButton(onPressed: ()=> _deleteNoteDialog(note),
                      icon: Icon(Icons.delete)),
                ],
                ),
              );
            },
                separatorBuilder: (_,_) => const Divider(height: 1,),
                itemCount: notes.length);
          }
      ), 
      floatingActionButton: FloatingActionButton(onPressed: _addNoteDialog, 
      child: Icon(Icons.add),
      ),
    );
  }
}
