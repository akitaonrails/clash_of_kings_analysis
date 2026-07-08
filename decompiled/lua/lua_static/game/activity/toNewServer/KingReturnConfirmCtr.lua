---王者归来 认证码界面ctr
local KingReturnConfirmCtr = class("KingReturnConfirmCtr")

-----------------------消息协议-----------------------------


local   KingReturnConfirmInstance =  KingReturnConfirmInstance or nil
function KingReturnConfirmCtr.getInstance()
	if  KingReturnConfirmInstance == nil then
        KingReturnConfirmInstance = KingReturnConfirmCtr.new()
	end
	return KingReturnConfirmInstance
end
function KingReturnConfirmCtr.purge()
    KingReturnConfirmInstance = nil
end

function KingReturnConfirmCtr:ctor()
    self.tipsNum = 0
end



--请求认证码
function KingReturnConfirmCtr:reqUIData()  
    utils.requestServer( 'luckyReturnNewServerReward.getKey', 
    {}, nil, function ( tbl )
    
	   self.code = tbl.key
	   CCSafeNotificationCenter:postNotification("KingReturnConfirmView_refresh")
    end )
   
end
function KingReturnConfirmCtr:reqEnterNewServer()  
    utils.requestServer( 'luckyReturnNewServerReward.toNewServers', 
    {}, nil, function ( tbl )
         self:goNewServer()
    end )
   
end

function KingReturnConfirmCtr:goNewServer( )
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
    cc.UserDefault:getInstance():flush()
    CCDeviceForLua:call("cancelNotice", -1)
    require "game.command.UserCleanPostCmd"
    local cmd = UserCleanPostCmd.create()
    cmd:send()
    GameController:call("reloadGame") 
  
end



function KingReturnConfirmCtr:getTipsCount ()
    return self.tipsNum
end

function KingReturnConfirmCtr:getObjIcon()
    local spr = getSafeSprite("newServerIcon_1.png", "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
    return spr
end

function KingReturnConfirmCtr:getObjName ()
    return getLang("45005684") 
end

function KingReturnConfirmCtr:createView (viewSize)
 
    local view = Drequire("game.activity.toNewServer.KingReturnConfirmView"):create(viewSize, self)
    return view
end

return KingReturnConfirmCtr
