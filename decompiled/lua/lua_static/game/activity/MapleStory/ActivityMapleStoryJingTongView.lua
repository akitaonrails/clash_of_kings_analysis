local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryJingTongView = class("ActivityMapleStoryJingTongView",
	function()
		return PopupBaseView:create()
	end
)

ActivityMapleStoryJingTongView.__index = ActivityMapleStoryJingTongView

function ActivityMapleStoryJingTongView:create(info)
	local view = ActivityMapleStoryJingTongView.new()
	Drequire("game.activity.MapleStory.ActivityMapleStoryJingTongView_ui"):create(view, 1)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
	self.info = info
	if view:initView() then
		return view
	else
		return nil
	end
end

function ActivityMapleStoryJingTongView:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "ActivityMapleStory_face")
	CCLoadSprite:call("loadDynamicResourceByName", "Common_3")
	CCLoadSprite:call("loadDynamicResourceByName", "goods")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_01")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_02")
	CCLoadSprite:call("loadDynamicResourceByName", "goods_03")
end

function ActivityMapleStoryJingTongView:onEnter()
end

function ActivityMapleStoryJingTongView:onExit()
	
end

function ActivityMapleStoryJingTongView:onBtnTipsClick()
	local params = {}
	params.title = getLang("108730")
    params.info = getLang("52792736")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

function ActivityMapleStoryJingTongView:initView()
	self.ui.m_lblTitle:setString(getLang("52792722"))
	self.ui.m_lblLv:setString("Lv.")
	self.ui.m_lblListTitle:setString(getLang("52792723"))
	self.ui.m_nodeBar:setVisible(false)
	if next(self.info) then
		local cfg = ActivityMapleStoryConfig:getMapConfig(self.info.configId)
		local picCfg = cfg.banner
		if picCfg ~= "" then
			--banner
			local bannerPic = string.format("banner_ms_jingtong_%s.png", picCfg)
			self.ui.m_sprBanner:setSpriteFrame(CCLoadSprite:call("loadResource", bannerPic))
			--图标
			local icon = string.format("icon_ms_%s.png", picCfg)
			self.ui.m_sprHead:setSpriteFrame(CCLoadSprite:call("loadResource", icon))
		end
		self.ui.m_lblName:setString(getLang(cfg.area_name))
		self.ui.m_lblLvNum:setString(self.info.card.cardLv)

		-- self.ui.m_lblPercent:setString(string.format("%s/%s", self.info.card.cardNum, self.info.card.cardMax))
		-- local percent = tonumber(self.info.card.cardNum)/tonumber(self.info.card.cardMax)
		-- if percent < 0 then
		-- 	percent = 0.0
		-- elseif percent > 1 then
		-- 	percent = 1.0
		-- end
		--self.ui.m_sprProgress:setScaleX(percent)
		self.m_data = ActivityMapleStoryConfig:tblToArray(self.info.card.cardData)
		self.ui.m_lblLv:setPositionX(self.ui.m_lblName:getPositionX() + self.ui.m_lblName:getContentSize().width + 10)
		self.ui.m_lblLvNum:setPositionX(self.ui.m_lblLv:getPositionX() + self.ui.m_lblLv:getContentSize().width + 5)
		self:initTableView();
	end

	return true
end

function ActivityMapleStoryJingTongView:initTableView()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_nodeList:removeAllChildren()
    local size = self.ui.m_nodeList:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_nodeList:addChild(self.m_tableView)
	self.m_tableView:reloadData()
end

function ActivityMapleStoryJingTongView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local curShopData = self.m_data
    if luaIdx > #curShopData then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.MapleStory.ActivityMapleStoryJingTongCell"):create()
    end
    cell:refreshCell(curShopData[luaIdx], idx)
    return cell
end

function ActivityMapleStoryJingTongView:numberOfCellsInTableView()
    local shopItemList = self.m_data
    local num = shopItemList and math.ceil(#shopItemList / 2) or 2
	return num
end

function ActivityMapleStoryJingTongView:numberOfGridsInCell()
    return 2
end

function ActivityMapleStoryJingTongView:gridSizeForTable()
    return 300, 120
end

return ActivityMapleStoryJingTongView