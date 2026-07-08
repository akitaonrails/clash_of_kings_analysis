DataRecordCmd = class("DataRecordCmd", LuaCommandBase)

function DataRecordCmd.create(type, para, data)
  local ret = DataRecordCmd.new()
  ret:initWithName("stat.log")
  ret:putParam("type",CCInteger:create(type))
  if (para:count() > 0) then
  	ret:putParam("param", para)
  end

  if (data:count() > 0) then
  	ret:putParam("data", data)
  end
  --ret.callback=func
  return ret
end

function DataRecordCmd:handleReceive( dict )
  MyPrint("DataRecordCmd:handleReceive")
  local cmdname = dict:valueForKey("cmd"):getCString()
  if cmdname ~= "stat.log" then
    return false
  end
  
  return true
end