

local SkyCityBagBoxInfoView = class("SkyCityBagBoxInfoView",
function()
    return PopupBaseView:create()
end
)

function SkyCityBagBoxInfoView:create(itemId)
    local view = SkyCityBagBoxInfoView.new()
    Drequire("game.SkyCity.Bag.SkyCityBagBoxInfoViewNew_ui"):create(view, 0)
	if view:initView(itemId) == false then
		return nil
	end
  	return view
end

function SkyCityBagBoxInfoView:initView(itemId)
    self.ctl = require("game.SkyCity.Bag.SkyCityBagController").getInstance()

    self.ui.m_title:setString(getLang("600073"))
    self:initList()
    -- dump(itemId)
    self.rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "para1")
    -- dump(self.rewardId)
    local rewardInfoStr = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", tostring(itemId), "reward_info")
    self.rewardInfo = string.split(rewardInfoStr, "|")
    local function refreshRewards(rewardData)  
        self.decorations = rewardData
        self.m_tableView:reloadData()
    end
    
    local isSortReward = false
    if self.rewardInfo and not string.isNilOrEmpty(self.rewardInfo[3]) and self.rewardInfo[3] ~= "0" then
        isSortReward = true
    end
    local rewardData = self.ctl:getRewardAwardById(self.rewardId)
    if not table.isNilOrEmpty(rewardData) then
        refreshRewards(rewardData)
    else
        self.ctl:reqGetAward(self.rewardId, function(rewardData) 
            refreshRewards(rewardData)
        end, isSortReward)
    end
    
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    return true
end

function SkyCityBagBoxInfoView:initList()
    if  self.m_tableView == nil then 
        local delegate = {}
	    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

        local size =self.ui.m_listNode:getContentSize()
        self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
        self.m_tableView:setDelegate(delegate)
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        -- self.m_tableView:reloadData()
        self.ui.m_listNode:addChild(self.m_tableView)
    end
end

function SkyCityBagBoxInfoView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.decorations then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.SkyCity.Bag.SkyCityBoxRewardIcon"):create() 
    end

    -- dump(self.decorations[luaIdx], "耍啊心")
    cell:refreshCell(self.decorations[luaIdx])
    return cell
end

function SkyCityBagBoxInfoView:numberOfCellsInTableView()
    return math.ceil(#self.decorations / 4)
end

function SkyCityBagBoxInfoView:numberOfGridsInCell()
    return 4
end

function SkyCityBagBoxInfoView:gridSizeForTable()
    return 124, 124
end

function SkyCityBagBoxInfoView:refreshData()
    if self.rewardInfo and not string.isNilOrEmpty(self.rewardInfo[3]) and self.rewardInfo[3] ~= "0" then --赛季箱
		return
	end
    local rwd = GlobalData:call("getCachedRewardData", self.m_rewardId)
    local rwdData = arrayToLuaTable(rwd)
    self.decorations = rwdData
    self.m_tableView:reloadData()
end

-- function SkyCityBagBoxInfoView:onEnter()
--     registerScriptObserver(self, self.refreshData, MSG_GET_REWARD_DETAIL_BACK)
-- end

function SkyCityBagBoxInfoView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function SkyCityBagBoxInfoView:onCloseClick()
    self:call("closeSelf")
end

function SkyCityBagBoxInfoView:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function SkyCityBagBoxInfoView:onTouchMoved( x,y )
    
end
function SkyCityBagBoxInfoView:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end
return SkyCityBagBoxInfoView