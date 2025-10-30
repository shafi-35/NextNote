import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'notes.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {

  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLogin = true;
  bool _loading = false;

  final supabase = Supabase.instance.client;

  Future<void> submit() async{
    setState(() {
      _loading = true;
    });
    try{
      if(_isLogin){
        await supabase.auth.signInWithPassword(
          email: _email.text.trim(),
          password: _password.text
        );

        if(!mounted) return; 
        Navigator.pushReplacement(context, 
        MaterialPageRoute(builder: (_) => const NotesPage())
        );

      } else{
        final AuthResponse res = await supabase.auth.signUp(
            email: _email.text.trim(),
            password: _password.text
        );
        final String? userId = res.user?.id;
        if(userId != null){
          await supabase.from("users").insert({
            "user_id": userId,
            "email": _email.text.trim(),
            "image_url": ""
    });
        }

        setState(() {
          _isLogin = true;
        });
      }



    } on AuthApiException catch(e){
      print(e.message);
    } catch(e){
      print(e);
    } finally{
      if(mounted){
        setState(() {
          _loading = false;
        });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final title = _isLogin ? "Login" : "SignUp";
    return Scaffold(
      appBar:
      AppBar(title: Text(title),),
      body: Center(
        child: ConstrainedBox(constraints: BoxConstraints(maxWidth: 450),

          child: Padding(padding: EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                      labelText: "Email",
                      border: OutlineInputBorder()
                  ),
                ),
                SizedBox(height: 16,),

                TextField(
                  controller: _password,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Password",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 16,),
                SizedBox(
                  width: double.infinity,
                  height: 40,
                  child: FilledButton(
                      onPressed: _loading
                          ? null
                          : submit,
                      child: _loading
                          ? SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2,),)
                          : Text(title)
                  ),
                ),

                TextButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() => _isLogin = !_isLogin),
                    child: Text(
                        _isLogin ? "Don't have account? Sign up"
                            : "Already have account? login"
                    ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
