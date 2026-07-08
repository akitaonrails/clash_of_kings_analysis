-- 新海域投石机和王座信息view
local SeaWarThroneInfoView = class("SeaWarThroneInfoView", function()
        return PopupBaseView:create()
    end
)
SeaWarThroneInfoView.__index = SeaWarThroneInfoView

function SeaWarThroneInfoView:create(params)
    local view = SeaWarThroneInfoView.new()
    Drequire("game.seaWar.throne.SeaWarThroneInfoView_ui"):create(view)
    if view:initView(params) then
        return view
    else
        return nil
    end
end

function SeaWarThroneInfoView:initView(params)
    local function TouchEvent(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
    self.params = params
    if not string.isNilOrEmpty(self.params.campId) then
        self.ui.m_titleLabel3:setPositionY(-60)
        self.swCtrl:reqFightKingBuildOccupyInfo(self.params.pointId)
    end
    self:setView()
    return true
end

function SeaWarThroneInfoView:setView()
    self.ui.m_titleLabel:setString(getLang(self.params.title))
    if self.params.showOriginDes then
        self.ui.m_titleLabel3:setString(self.params.desc)
    else
        self.ui.m_titleLabel3:setString(getLang(self.params.desc))
    end
    self:updateInfo()
end

function SeaWarThroneInfoView:updateInfo()
    local now = GlobalData:call("getTimeStamp")
    if atoi(self.params.et) > 0 and atoi(self.params.et) > 0 then
        if now < atoi(self.params.st) then
            self.ui.m_titleLabel1:setString(getLang("110072"))
            local leftTime = math.max(0, atoi(self.params.st) - now)
            self.ui.m_titleLabel2:setString(CC_SECTOA(leftTime))
        elseif now >= atoi(self.params.et) then
            self.ui.m_titleLabel1:setString(getLang("138389"))
            self.ui.m_titleLabel2:setString("")
        else
            self.ui.m_titleLabel1:setString(getLang("110071"))
            local leftTime = math.max(0, atoi(self.params.et) - now)
            self.ui.m_titleLabel2:setString(CC_SECTOA(leftTime))
        end
    else
        self.ui.m_titleLabel1:setString(getLang("115359"))
        self.ui.m_titleLabel2:setString("")
    end
end

function SeaWarThroneInfoView:refreshView(data)
    if data then
        self.ui.m_nodeOccupy:setVisible(true)
        self:setKingInfo(data)
        self:setCampInfo(data)
    end
end

function SeaWarThroneInfoView:setKingInfo(data)
	self.ui.m_headNode:removeAllChildren()
	if data.uid ~= "" then
		self.ui.m_lblInfo1:setString(string.format("#%s(%s)", data.serverId, data.name) )
		if (data.pic == "") then
			data.pic = "g044.png"
		else
			data.pic = data.pic .. ".png"
		end

		local icon = CCLoadSprite:call("createSprite", data.pic, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
		CCCommonUtilsForLua:setSpriteMaxSize(icon, 60, true)
		self.ui.m_headNode:addChild(icon)

		if (CCCommonUtilsForLua:call("isUseCustomPic", data.picVer)) then
			local headImgNode = HFHeadImgNode:call("create")

			local picUrl = CCCommonUtilsForLua:call("getCustomPicUrl", data.uid, data.picVer)
			headImgNode:call("initHeadImgUrl2", self.ui.m_headNode, picUrl, 1.0, 60, true)
		end
	end
end

function SeaWarThroneInfoView:setCampInfo(data)
    self.ui.m_lblInfo3:setString(string.format("%s / %s", atoi(data.curContains), atoi(data.maxContains)))
    self.swCtrl:updateCampOccupyNode(self.params.campId, self.params.unionId, self.ui.m_sprCamp1, self.ui.m_sprCamp2)
    self.ui.m_lblInfo2:setString(self.swCtrl:getCampNameById(self.params.campId))
end

function SeaWarThroneInfoView:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end

function SeaWarThroneInfoView:onTouchMoved(x, y)
end

function SeaWarThroneInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchLayer, x, y) and not self.onTouch then
        self:onCloseButtonClick()
    end
end

function SeaWarThroneInfoView:onEnter()
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateInfo(dt) end, 1, false))  
    gNotifierCenter:listen("MsgUpdateFightKingBuildOccupyInfo", self.refreshView, self) 
end

function SeaWarThroneInfoView:onExit()
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
    gNotifierCenter:ignoreScope(self)
end

function SeaWarThroneInfoView:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
    local scene = WorldMapView:call("instance")
    if nil ~= scene then
        scene:call("resetClickState")
    end
end

return SeaWarThroneInfoView
