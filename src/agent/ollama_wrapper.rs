use serde::{Serialize, Deserialize};
use serde_json;


#[derive(Serialize, Deserialize, Debug)]
enum Event{
    Message {role: String, content: String, tool_calls: Vec<String>},
    ToolStarted {id:u64}, 
    ToolFinished {id: u64, output: String}
}

pub async fn stuff()->anyhow::Result<()>{


    
    Ok(())

}