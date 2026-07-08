local ArenaPro = class("ArenaPro", function()
        return cc.Layer:create()
    end
)
ArenaPro.__index = ArenaPro

local Drequire = Drequire
------------------------------------------ ArenaPro Start --------------------------------------------

function ArenaPro:create()
	local view = ArenaPro.new()
    Drequire("game.Arena.ArenaPro_ui"):create(view)
	if view:initView() == false then
		return nil
	end
  	return view
end

function ArenaPro:initView()
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_pNode10:setScale(2.0)
        self:setPositionY(-350)
    else
        self:setPositionY(-196)
    end

    local winsize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(cc.p(0.5, 0.5))
    self:setPositionX(winsize.width * 0.5)

    self:refreshView()
end

function ArenaPro:onEnterFrame()
    local now = LuaController:call("getTimeStamp")
    local left = ArenaController.getInstance().endTime - now
    left = math.max(0, left)
    local total = ArenaController.getInstance().totalTime
    local pro = 0
    if total > 0 then
        pro = left / total
    end
    self.ui.m_time:setString(getLang("164056", format_time(left)))
    tolua.cast(self.ui.m_timeProgress, "cc.ProgressTimer"):setPercentage((1 - pro) * 100)

    self.ui.m_greenScore:setString(getLang("165266", CC_CMDITOA(ArenaController.getInstance().m_score)))
    self.ui.m_blueScore:setString(getLang("106235", CC_CMDITOA(ArenaController.getInstance().m_opponentScore)))
end

function ArenaPro:refreshView()
    self:setVisible(false)

    local sceneid = SceneController:call("getCurrentSceneId")
    local serverType = GlobalData:call("shared"):getProperty("serverType")
    MyPrint("UIComponent:initInLua serverType is "..tostring(serverType))
    local isInArenaWorld = false
    if serverType == ServerType.SERVER_ARENA or serverType == ServerType.SERVER_ARENA_TEST then
        isInArenaWorld = true
    end
    -- 世界 
    if sceneid == 11 and isInArenaWorld then
        self:setVisible(true)

        local winsize = cc.Director:getInstance():getIFWinSize()
        local cnt = WorldController:call("getCurrentMarchCount")
        if CCCommonUtilsForLua:call("isIosAndroidPad") == true then
            if cnt > 0 then
                self:setPositionX(winsize.width * 0.6)
            else
                self:setPositionX(winsize.width * 0.5)
            end
        else
            if cnt > 1 then
                self:setPositionX(winsize.width * 0.62)
            else
                self:setPositionX(winsize.width * 0.5)
            end
        end
    end
end

function ArenaPro:onEnter()
    registerScriptObserver(self, self.refreshView, "scene_changed")
    registerScriptObserver(self, self.refreshView, "msg_queue_remove")
    if self.entry == nil then
        local scheduler = cc.Director:getInstance():getScheduler()
        self.entry = scheduler:scheduleScriptFunc(function() self:onEnterFrame() end, 1.0, false)
    end
end

function ArenaPro:onExit()
    unregisterScriptObserver(self, "scene_changed")
    unregisterScriptObserver(self, "msg_queue_remove")
    local scheduler = cc.Director:getInstance():getScheduler()
    if self.entry ~= nil then
        scheduler:unscheduleScriptEntry(self.entry)
    end
end

return ArenaPro







