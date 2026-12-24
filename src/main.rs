use std::env; 

fn main(){
    unsafe{
        daemonize();
    }
    let args: Vec<String> = env::args().collect(); 
    dbg!(args);
}
