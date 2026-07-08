local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local Utils = Drequire('game.formationTrain.utils.Utils')
local ActivityMapleStoryAutoResultDlg = class("ActivityMapleStoryAutoResultDlg",
    function()
        return PopupBaseView:create()
    end
)
ActivityMapleStoryAutoResultDlg.__index = ActivityMapleStoryAutoResultDlg

function ActivityMapleStoryAutoResultDlg:create(data)
    local view = ActivityMapleStoryAutoResultDlg.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryAutoResultDlg_ui"):create(view)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
    if view:initView(data) then
        return view
    end
    return nil
end

function ActivityMapleStoryAutoResultDlg:ctor()
	CCLoadSprite:call("loadDynamicResourceByName", "Common_666")
end

function ActivityMapleStoryAutoResultDlg:onEnter()
end

function ActivityMapleStoryAutoResultDlg:onExit()
end

function ActivityMapleStoryAutoResultDlg:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function ActivityMapleStoryAutoResultDlg:onTouchMoved(x, y)
    self.touchedInView = false
end

function ActivityMapleStoryAutoResultDlg:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        --self:onCloseButtonClick()
    end
end

function ActivityMapleStoryAutoResultDlg:initView(data)
    self.data = data
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self.ui.m_lblTitle:setString(getLang("52792761"))
    self.ui.m_lblTimeDesc:setString(getLang("52792762"))
    self.ui.m_lblTime:setString(CC_SECTOA(data.time))
    self.ui.m_lblTime:setPositionX(self.ui.m_lblTimeDesc:getPositionX() + self.ui.m_lblTimeDesc:getContentSize().width + 5)
    self.ui.m_lblListTitle:setString(getLang("52792763"))
    self.ui.m_lblExpDesc:setString(getLang("52792764"))
    self.ui.m_lblExp:setString("0")
    self.ui.m_lblCost:setString(getLang("52792765"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnStop, getLang("52792766"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGoOn, getLang("52792767"))

    local toolInfo = ToolController:call("getToolInfoForLua", tonumber(self.data.itemid))
    if toolInfo then
        self.ui.m_sprItem:setVisible(true)
        self.ui.m_sprItem:setSpriteFrame(CCLoadSprite:call("loadResource", toolInfo:getProperty("icon") .. ".png"))
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprItem, 71, true)
    end
    self.ui.m_lblCount:setString(tostring(self.data.itemcount))
    self.ui.m_lblExp:setString(tostring(self.data.exp))
    self.ui.m_sprExp:setSpriteFrame(CCLoadSprite:call("loadResource", data.exp_icon))
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprExp, 47, true)

    self.m_listData = data["list"] or {}
    self.ui.m_lblNoTreasureTips:setString(getLang("52792760"))
    self.ui.m_lblNoTreasureTips:setVisible(#self.m_listData == 0)
    self:showTableView()
    return true
end

function ActivityMapleStoryAutoResultDlg:showTableView()
    if not self.m_tableView then
        self.m_tableView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
        self.ui.m_nodeList:addChild(self.m_tableView)
    end
    self.m_tableView:reloadData()
end

function ActivityMapleStoryAutoResultDlg:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx > #self.m_listData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.activity.MapleStory.ActivityMapleStoryAutoResultDlgCell'):create()
	end
	cell:refreshCell(self.m_listData[dataIdx], idx);
	return cell
end

function ActivityMapleStoryAutoResultDlg:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_listData / 4)
end

function ActivityMapleStoryAutoResultDlg:numberOfGridsInCell(tab)
	return 4
end

function ActivityMapleStoryAutoResultDlg:gridSizeForTable(tab, idx)
	return 125, 125
end

function ActivityMapleStoryAutoResultDlg:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end

function ActivityMapleStoryAutoResultDlg:onBtnStopClick()
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryAutoStop")
    self:onCloseButtonClick()
end

function ActivityMapleStoryAutoResultDlg:onBtnGoOnClick()
    CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryAutoGoOn")
    self:onCloseButtonClick()
end

function ActivityMapleStoryAutoResultDlg:setGoOnBtnStatus(canGoOn)
    self.ui.m_btnGoOn:setEnabled(canGoOn)
end

return ActivityMapleStoryAutoResultDlg