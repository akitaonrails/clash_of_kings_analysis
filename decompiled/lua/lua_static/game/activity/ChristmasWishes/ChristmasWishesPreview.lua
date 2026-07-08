-- @Author:fenghaibin 
-- @Date: 2019-12-6
-- @Description: 圣诞祝福-抽奖池奖励预览

local ChristmasWishesPreview = class("ChristmasWishesPreview", PopupBaseView)
function ChristmasWishesPreview:create(data)
    local view = ChristmasWishesPreview.new()
    Drequire("game.activity.ChristmasWishes.ChristmasWishesPreview_ui"):create(view, 0)
    view.ctl = require("game.activity.ChristmasWishes.ChristmasWishesController").getInstance()

    if view:initView(data) then 
    	return view 
    end
end

function ChristmasWishesPreview:initView(data)
    -- utils.dump(data,"ChristmasWishesPreview:initView ")
    self.m_data = data
    self:prepareData()
    self.isShowNum = true
    self.ui.m_rwdHeadTxt:setString(getLang("9461245"))  -- 9461245=开礼物有概率获得：

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:reloadData()
    self.ui.m_listNode:addChild(self.m_tableView)

    return true
end

function ChristmasWishesPreview:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end
    
    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.activity.ChristmasWishes.ChristmasWishesPreviewCell"):create(self.ui.m_listNode) 
    end
    local function selectCb(itemId)
        return self.selectId == atoi(itemId)
    end
    cell:refreshCell(self.m_data[luaIdx], selectCb, self.isShowNum)
    return cell
end

function ChristmasWishesPreview:numberOfCellsInTableView()
    -- cclog("ChristmasWishesPreview:numberOfCellsInTableView %s",#self.m_data)
    return math.ceil(#self.m_data / 4)
end

function ChristmasWishesPreview:numberOfGridsInCell()
    return 4
end

function ChristmasWishesPreview:gridSizeForTable()
    return 120, 120
end

function ChristmasWishesPreview:onClickBtnClose( )
    PopupViewController:call("removePopupView", self)
end

function ChristmasWishesPreview:onShowRateBtn()
    if self.isShowNum then
        self.ui.m_rwdHeadTxt:setString(getLang("350406")) -- 350406=获得概率
        self.isShowNum = false
    else
        self.ui.m_rwdHeadTxt:setString(getLang("9461245"))  -- 9461245=开礼物有概率获得：
        self.isShowNum = true
    end

    self.m_tableView:reloadData()
end

function ChristmasWishesPreview:onComfirmBtn(  )
    PopupViewController:call("removePopupView", self)
end

function ChristmasWishesPreview:prepareData( )
    if not table.isNilOrEmpty(self.m_data) then
        local total = 0
        for i,v in ipairs(self.m_data) do
            total = total + tonumber(v.power)
        end        
        for i,v in ipairs(self.m_data) do
            v.rate = string.format("%.2f",tonumber(v.power) / total * 100)
        end
    end
end

return ChristmasWishesPreview