--英雄招募icon入口

local HeroBPIcon = class("HeroBPIcon",cc.Node)

function HeroBPIcon:create(actId)
    local view = HeroBPIcon.new()
	CCLoadSprite:call("loadDynamicResourceByName", "HeroBP_face")
	utils.getExtendClass( "Template_ui" ):create(view,"HeroBPIcon.ccbi",0,nil,true,{"onClickHeroBP"})
    if view:initView(actId) then
        return view
    end
end

function HeroBPIcon:initView(actId)
	self.ctrl = require("game.HeroBP.HeroBPController").getInstance()
	self.actId = actId
	local HeroBPConfig = Drequire("game.HeroBP.HeroBPConfig")
	local config = HeroBPConfig:getConfig(actId)
	local iconName = config and config.iconName 
	local sf = CCLoadSprite:call("getSF", iconName..".png")
	self.ui.m_sprIcon:setSpriteFrame(sf)
	local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",   self.actId, "name")
	self.ui.m_heroBPName:setString(getLang(name))
	
	self:refreshRed()
	return true
end
function HeroBPIcon:refreshRed()
	local red = self.ctrl:getRedDot(self.actId)
    self.ui.m_redDotNode:setVisible(red > 0)
	self.ui.m_redDotLabel:setString(red)
end
function HeroBPIcon:updateTime(dt)
    local endTime = ActivityController.getInstance():getActRangeTime(self.actId)
	if not endTime then return end
	 local leftTime = endTime -  getWorldTime()
	if leftTime > 0 then
		self.ui.m_lbTime:setString( CC_SECTOA(leftTime))
	else
		self.ui.m_lbTime:setString(getLang("4249604"))
    end
	
end
function HeroBPIcon:onEnter(  )
	registerScriptObserver(self, self.refreshRed, "HeroBP_refresh")
	-- self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
	-- 	self:updateTime(dt)
	-- 		end, 1, false))
	if self.entry then
		unscheduleLuaScriptFunc(self.entry)
		self.entry = nil
	end
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
	 self:updateTime(0)
end
function HeroBPIcon:onExit(  )
	unregisterScriptObserver(self, "HeroBP_refresh")
	-- if self.entry then
    --     self:getScheduler():unscheduleScriptEntry(self.entry)
    -- end
	unscheduleLuaScriptFunc(self.entry)
	self.entry = nil
end

function HeroBPIcon:onClickHeroBP()
	self.ctrl:showPopView(self.actId)
end


return HeroBPIcon
