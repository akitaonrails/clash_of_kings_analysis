--[[ 
    战损玩家促活活动-控制类
	2019.4.2	Awen
 ]]

local TurntableController = class("TurntableController")

local __instance = nil
function TurntableController.getInstance()
	if nil == __instance then
		__instance = TurntableController.new()
	end
	return __instance	
end

-- 打开转盘界面 
function TurntableController:openView( id )
    if id == nil or id == '' then
        Dprint("TurntableController:openView [error: id is empty]")
        return
    end
    local view = Drequire("game.activity.Turntable.TurntableView").create(id)
    PopupViewController:addPopupView(view)
end

--------------------------------------------------------
--[[ 获取信息消息 ]]
local TurntableInfoCmd = class("TurntableInfoCmd", LuaCommandBase)
function TurntableInfoCmd.req()
    Dprint("TurntableController: TurntableInfoCmd.req")
	local ret = TurntableInfoCmd.new()
	ret:initWithName("turntable.getInfo")
	ret:send()
end

function TurntableInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("TurntableController: TurntableInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("TurntableView:setInfoData",params)
	return true
end

-- 打开界面获取信息
function TurntableController:reqInfo()
    Dprint("TurntableController:reqInfo")
    TurntableInfoCmd.req()
end

--------------------------------------------------------
--[[ 抽奖消息 ]]
 local TurntableDrawCmd = class("TurntableDrawCmd", LuaCommandBase)
 function TurntableDrawCmd.req()
     Dprint("TurntableController: TurntableDrawCmd.req")
     local ret = TurntableDrawCmd.new()
     ret:initWithName("turntable.draw")
     ret:send()
 end
 
 function TurntableDrawCmd:handleReceive(dict)
     local flag, params = self:parseMsg(dict)
     Dprint("TurntableController: TurntableDrawCmd:handleReceive | parse flag=", flag)
     if (type(flag) == "boolean") then
         return flag
     end
     CCSafeNotificationCenter:postNotification("TurntableView:setDrawData",params)
     return true
 end

-- 抽奖
function TurntableController:reqDraw(  )
    Dprint("TurntableController:reqDraw")
    TurntableDrawCmd.req()
end


return TurntableController