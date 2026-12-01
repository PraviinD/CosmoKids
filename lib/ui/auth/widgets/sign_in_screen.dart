import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../data/repositories/providers.dart';
import '../view_models/auth_view_model.dart';
import '../../core/widgets/cosmo_theme.dart';
import '../../core/widgets/planet_orb.dart';

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override ConsumerState<SignInScreen> createState()=>_SignInScreenState();
}
class _SignInScreenState extends ConsumerState<SignInScreen>{
  final formKey=GlobalKey<FormState>();
  final email=TextEditingController();
  final password=TextEditingController();
  final nickname=TextEditingController();
  bool registering=false;
  bool obscure=true;
  bool adultConfirmed=false;
  @override void dispose(){email.dispose();password.dispose();nickname.dispose();super.dispose();}
  Future<void> _submit() async {
    if(!(formKey.currentState?.validate()??false))return;
    if(registering && !adultConfirmed){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:Text('A parent or adult guardian must confirm account ownership.')));
      return;
    }
    FocusScope.of(context).unfocus();
    try{
      final vm=ref.read(authViewModelProvider.notifier);
      if(registering){await vm.signUp(email.text,password.text,nickname.text,ref.read(learningModeProvider));}
      else {await vm.signIn(email.text,password.text);}
      if(mounted){
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content:Text('Welcome to CosmoKids!')));
        if (context.canPop()) {
          context.pop();
        } else {
          context.go('/profile');
        }
      }
    }catch(e){if(mounted)ScaffoldMessenger.of(context).showSnackBar(SnackBar(content:Text('Sign in failed: $e')));}
  }
  @override Widget build(BuildContext context){
    final busy=ref.watch(authViewModelProvider).isLoading;
    final ready=ref.watch(firebaseReadyProvider);
    final mode=ref.watch(learningModeProvider);
    return Scaffold(body:SpaceBackground(child:Center(child:SingleChildScrollView(
      padding:const EdgeInsets.all(24),child:ConstrainedBox(constraints:const BoxConstraints(maxWidth:420),child:Form(key:formKey,
        child:Column(children:[
          const PlanetOrb(name:'Earth',diameter:120),const SizedBox(height:12),
          RichText(text:const TextSpan(children:[TextSpan(text:'Cosmo',style:TextStyle(fontSize:36,fontWeight:FontWeight.w900,color:Colors.white)),
            TextSpan(text:'Kids',style:TextStyle(fontSize:36,fontWeight:FontWeight.w900,color:CosmoColors.amber))])),
          const SizedBox(height:8),Text(registering?'Create adult account':'Grown-up sign in',style:Theme.of(context).textTheme.titleLarge),
          const Text('Save universes and track verified space points',style:TextStyle(color:CosmoColors.muted),textAlign:TextAlign.center),
          const SizedBox(height:20),
          if(!ready)const GlassCard(child:Text('Firebase isn’t configured yet. Offline exploration works; online accounts require flutterfire configure.')),
          if(registering)...[
            const SizedBox(height:12),TextFormField(controller:nickname,maxLength:20,
              decoration:const InputDecoration(labelText:'Public nickname (not your real name)',prefixIcon:Icon(Icons.person_outline)),
              validator:(v)=>RegExp(r'^[A-Za-z0-9 _-]{2,20}$').hasMatch(v?.trim()??'')?null:'Use 2–20 letters or numbers.'),
          ],
          const SizedBox(height:12),TextFormField(controller:email,keyboardType:TextInputType.emailAddress,autofillHints:const [AutofillHints.email],
            decoration:const InputDecoration(labelText:'Email',prefixIcon:Icon(Icons.email_outlined)),
            validator:(v)=>(v??'').contains('@')?null:'Enter an email address.'),
          const SizedBox(height:12),TextFormField(controller:password,obscureText:obscure,
            decoration:InputDecoration(labelText:'Password',prefixIcon:const Icon(Icons.lock_outline),
              suffixIcon:IconButton(onPressed:()=>setState(()=>obscure=!obscure),icon:Icon(obscure?Icons.visibility:Icons.visibility_off))),
            validator:(v)=>(v??'').length>=6?null:'Enter at least 6 characters.'),
          const SizedBox(height:15),ModeSwitch(mode:mode,onChanged:(v)=>ref.read(learningModeProvider.notifier).set(v)),
          if(registering) CheckboxListTile(
            value:adultConfirmed,
            title:const Text('I am an adult managing this learning account',style:TextStyle(fontSize:13)),
            onChanged:(v)=>setState(()=>adultConfirmed=v??false),
            controlAffinity:ListTileControlAffinity.leading,
            contentPadding:EdgeInsets.zero,
          ),
          const SizedBox(height:18),SizedBox(width:double.infinity,child:CosmoButton(
            label:busy?'Working…':registering?'Create Account':'Sign In',onPressed:!ready||busy?null:_submit)),
          const SizedBox(height:7),TextButton(onPressed:busy?null:()=>setState(()=>registering=!registering),
            child:Text(registering?'Already have an account? Sign in':'Create an account')),
          TextButton(onPressed:()=>context.go('/'),child:const Text('Continue as visitor →',style:TextStyle(color:CosmoColors.cyan))),
          const Text('Adults manage accounts for younger children. Do not use children’s real names as nicknames.',
            textAlign:TextAlign.center,style:TextStyle(fontSize:11,color:CosmoColors.muted)),
        ]))),
    ))));
  }
}
