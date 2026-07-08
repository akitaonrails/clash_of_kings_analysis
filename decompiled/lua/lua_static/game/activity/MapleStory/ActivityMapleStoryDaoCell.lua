local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryDaoCell = class("ActivityMapleStoryDaoCell", function()
    return cc.Layer:create()
end)

ActivityMapleStoryDaoCell.__index = ActivityMapleStoryDaoCell

function ActivityMapleStoryDaoCell:create()
	local view = ActivityMapleStoryDaoCell.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryDaoCell_ui"):create(view)
    view:initView()
	return view
end

function ActivityMapleStoryDaoCell:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_banner_face")
end

function ActivityMapleStoryDaoCell:initView()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
	self.ui.m_lbllock:setString(getLang("52792735"))
	self.ui.m_lblProgressL:setString(getLang("52792714"))
	self.ui.m_lblProgressR:setString(getLang("52792714"))
	self.ui.m_lblProgressNumL:setString("0%")
	self.ui.m_lblProgressNumR:setString("0%")
end

function ActivityMapleStoryDaoCell:refreshCell(info)
	self.info = info or {}
    if next(info) then
        self.parentNode = info.parent
		--探索度显示
		if info.idx % 2 == 1 then
			self.ui.m_nodeProgressL:setVisible(false)
			self.ui.m_nodeProgressR:setVisible(true)
			self.ui.m_btnTips:setPositionX(603)
			self.ui.m_lblName:setPositionX(575)
			self.ui.m_lblName:setAnchorPoint(cc.p(1, 0.5))
		else
			self.ui.m_nodeProgressL:setVisible(true)
			self.ui.m_nodeProgressR:setVisible(false)
			self.ui.m_btnTips:setPositionX(37)
			self.ui.m_lblName:setPositionX(65)
			self.ui.m_lblName:setAnchorPoint(cc.p(0, 0.5))
		end

		--图鉴上面的红点
		self.ui.m_sprRed:setVisible(info.illustratedRedPoint == "1")

		local cfg = ActivityMapleStoryConfig:getMapConfig(info.configId)
		self.unlock = cfg.unlock
		local picName = cfg.banner
		local bannerPic = ""
		local barPic = "icon_ms_bar_" .. picName .. ".png"
		if self.unlock == "1" then
			self.ui.m_nodeLock:setVisible(false)
			self.ui.m_nodeName:setVisible(true)
			self.ui.m_sprProgress:setVisible(true)
			bannerPic = "banner_ms_" .. picName .. ".png"
		else
			self.ui.m_nodeLock:setVisible(true)
			self.ui.m_nodeName:setVisible(false)
			self.ui.m_sprProgress:setVisible(false)
			self.ui.m_nodeProgressL:setVisible(false)
			self.ui.m_nodeProgressR:setVisible(false)
			bannerPic = "banner_ms_" .. picName .. "_hui.png"
		end
		self.ui.m_lblName:setString(getLang(cfg.area_name))
		
		--背景图
		if picName ~= "" then
			self.ui.m_sprBanner:setSpriteFrame(CCLoadSprite:call("loadResource", bannerPic))
			self.ui.m_sprProgress:setSpriteFrame(CCLoadSprite:call("loadResource", barPic))
		end

		local tblEff = DataController.LuaEffectController:getMergeEffect(info.mapEffect)
		--当前宝藏属性
		self.arrEffect = ActivityMapleStoryConfig:tblToArray(tblEff)

		local percent = tonumber(info.actionTime)/tonumber(cfg.action)
		if percent < 0 then
			percent = 0.0
		elseif percent > 1 then
			percent = 1.0
		end
		--探索度
		percent = math.floor(percent*10000)/10000
		local perStr = string.format("%.2f%%", percent*100)
		self.ui.m_lblProgressNumL:setString(perStr)
		self.ui.m_lblProgressNumR:setString(perStr)
		self.ui.m_lblProgressNumL:setPositionX(self.ui.m_lblProgressL:getPositionX() + self.ui.m_lblProgressL:getContentSize().width + 5)
		self.ui.m_lblProgressR:setPositionX(self.ui.m_lblProgressNumR:getPositionX() - self.ui.m_lblProgressNumR:getContentSize().width - 5)
		self.ui.m_sprProgress:setScaleX(percent)
    end
end

function ActivityMapleStoryDaoCell:onBtnTipClick()
    local params = {}
    params.title = getLang("52792716")
    params.arrEffect = self.arrEffect
    local view = Drequire("game.activity.MapleStory.ActivityMapleStoryPropertyDlg"):create(params)
    PopupViewController:addPopupView(view)
end

function ActivityMapleStoryDaoCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        return true
    end
    return false
end

function ActivityMapleStoryDaoCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function ActivityMapleStoryDaoCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
    
    if self.parentNode and isTouchInsideVis(self.parentNode, x, y) then
        if self.ui.m_touchNode:isVisible() and isTouchInsideVis(self.ui.m_touchNode, x, y) then
			if self.unlock == "1" then
				if CCCommonUtilsForLua:isFunOpenByKey("maplestory_upgrade") then
					local view = Drequire("game.activity.MapleStory.ActivityMapleStoryEditViewNew"):create(self.info)
					PopupViewController:addPopupInView(view)
				else
					local view = Drequire("game.activity.MapleStory.ActivityMapleStoryEditView"):create(self.info)
					PopupViewController:addPopupInView(view)
				end
				
			else
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("52792735"))
			end
        end
    end
end

return ActivityMapleStoryDaoCell