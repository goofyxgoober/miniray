use nix::sys::stat::{umask,Mode};
use nix::sys::signal::{signal,SigHandler,Signal};
use std::fs::File; 
use std::os::unix::io::AsRawFd; 
use std::env; 
use nix::unistd::{ForkResult, fork};

pub unsafe fn daemonize() -> Result<(), Box<dyn std::error::Error>> {
    match fork()?{
        ForkResult::Parent {..} => std::process::exit(0),
        ForkResult::Child => {}
    }

    nix::unistd::setsid()?; 
    unsafe {
        signal(Signal::SIGHUP, SigHandler::SigIgn)?;
    }

    match fork()?{
        ForkResult::Parent { .. } => std::process::exit(0),
        ForkResult::Child => {}
    }

    env::set_current_dir("/")?;

    umask(Mode::empty()); 

    close_standard_fds(); 

    Ok(())
}

fn close_standard_fds(){
    for ds in 0..3{
        nix::unistd::close(fd).ok();
    }

    let dev_null = File::open("/dev/null").unwrap(); 
    nix::unistd::dup2(dev_null.as_raw_fd(),0).unwrap();//STDIN
    nix::unistd::dup2(dev_null.as_raw_fd(),1).unwrap();//STDOUT
    nix::unistd::dup2(dev_null.as_raw_fd(),2).unwrap();//STDERR

}