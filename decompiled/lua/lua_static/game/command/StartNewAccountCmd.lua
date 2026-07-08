--[[
    开始新游戏协议new_account,发送并返回成功后清理本地账号数据，发送user.clean.post协议，进入loading界面
]]
local StartNewAccountCmd = class("StartNewAccountCmd", LuaCommandBase)
local NEWACCOUNT_COMMAND = "new_account"
local NORMAL_SERVER = 0
local GREEN_SERVER = 1

--[[
greenType: 
default:-1:走getserverlist.php
		0:走getserverlist_memoryold.php,greenTag参数值为0 去正式服开始新游戏
		1:走getserverlist_memoryold.php,greenTag参数值为1 去怀旧服开始新游戏
]]
function StartNewAccountCmd.create(isOld,greenType)
    local ret = StartNewAccountCmd.new()
    ret:initWithName(NEWACCOUNT_COMMAND)
    ret:putParam("old",CCInteger:create(isOld))
	ret:putParam("confirm",CCInteger:create(1))
	if nil == greenType then
		greenType = -1
	end
    ret.greenType = greenType
    return ret
end
  
function StartNewAccountCmd:handleReceive( dict )
	GameController:call("getInstance"):call("removeWaitInterface")
    local tbl,params = self:parseMsg(dict,true)
	if type(tbl) == "boolean" then
        return tbl
	end
	--如果fb是登录状态的token 要把它清掉
	if CCCommonUtilsForLua:call("fbIsLogin") == true then
		FBUtiliesInLua:call("fbLogout")
		cc.UserDefault:getInstance():setIntegerForKey("fun_build_main_level", 0)
	end
	cc.UserDefault:getInstance():setStringForKey("account_uuid", "")
	cc.UserDefault:getInstance():setStringForKey("server_id", "")
	cc.UserDefault:getInstance():setStringForKey("game_uid", "")
	cc.UserDefault:getInstance():setStringForKey("buildcode", "")
	if (CCCommonUtilsForLua:call("getIsUseDES")) then
		DESUserDefault:call("setValueForKey", "account_uuid", "")
		DESUserDefault:call("setValueForKey", "game_uid", "")
		DESUserDefault:call("setValueForKey", "buildcode", "")		
    end
	cc.UserDefault:getInstance():setStringForKey("account_ip", "")
	cc.UserDefault:getInstance():setStringForKey("account_zone", "")
	cc.UserDefault:getInstance():setIntegerForKey("account_port", 0)
	
	cc.UserDefault:getInstance():setBoolForKey("TASK_TIPS_ON", true)
	cc.UserDefault:getInstance():setStringForKey("Guide_Fake", "")
    cc.UserDefault:getInstance():setStringForKey("Equp_Guide", "")
    
	--请求创建新号做下标记
	GlobalDataCtr.setGreenServerCache(self.greenType == GREEN_SERVER)
	CCUserDefault:sharedUserDefault():setIntegerForKey("new_account_green", self.greenType)
	cc.UserDefault:getInstance():flush()
	
	CCDeviceForLua:call("cancelNotice", -1)
	require "game.command.UserCleanPostCmd"
	local cmd = UserCleanPostCmd.create()
	cmd:send()
    GameController:call("reloadGame")
	return true
end
  
return StartNewAccountCmd