--[[ 
    日常奖励界面
 ]]
local NewUserActivityMainView = class("NewUserActivityMainView", PopupBaseView)

-- params
-- { 
--    firstViewKey="key_of_view", --要显示的view的key 
--    orientationCard="id_of_card", --月卡切页所需要定位的月卡ID
-- }
function NewUserActivityMainView:create(params)
    local view = NewUserActivityMainView.new(params)
    Drequire("game.NewUserActivity.NewUserActivityMainView_ui"):create(view, 8)
    if view:initView() then
        return view
    end
end

function NewUserActivityMainView:ctor(params)
    self.initParams = params
end

function NewUserActivityMainView:initView()
    if self:init(true, 0) == false then
        return false
    end

    self:registerTouchFuncs()
    self:setHDPanelFlag(true)
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    local isValid = self:initHeadTableView()
    return isValid
end

function NewUserActivityMainView:onEnter()
    self:setTitleName(getLang("133104"))    --133104=日常奖励
    registerScriptObserver(self, self.initHeadTableView, "NewUserActivityMainView:initHeadTableView")
end

function NewUserActivityMainView:onExit()
    CCSafeNotificationCenter:call("postNotification", "NewUserActivityIcon:updateRedTipCnt")
    unregisterScriptObserver(self, "NewUserActivityMainView:initHeadTableView")
end

function NewUserActivityMainView:onCleanup()

end

function NewUserActivityMainView:onTouchBegan(x, y)

    return true
end

function NewUserActivityMainView:onTouchMoved(x, y)

end

function NewUserActivityMainView:onTouchEnded(x, y)

end

function NewUserActivityMainView:getFirstShowViewCell( )
    local cellIndex = 0
    if self.initParams and self.initParams.firstViewKey and self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.key == self.initParams.firstViewKey then 
                cellIndex = k - 1
                break
            end
        end
    end
    if cellIndex >= 4 then
        local max_offx = self.ui.m_headTableView:getViewSize().width - self.ui.m_headTableView:getContentSize().width
         self.ui.m_headTableView:setContentOffset(cc.p(math.max( -142*(cellIndex+1-3),max_offx),0))
    end
    local cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
    return cell
end

function NewUserActivityMainView:initHeadTableView()
    self.curSelectIndex = nil
    self.curLayer = nil
    self.ctrlTbl = require("game.NewUserActivity.NewUserActivityMainController").getAvailableCtrlTbl()
    if not self.ctrlTbl or #self.ctrlTbl == 0 then
        return false
    end

    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)
    local cell = self:getFirstShowViewCell()
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
    return true
end

function NewUserActivityMainView:tableCellHighlight(tab, cell)
    if cell then
        cell:setTouchScaled(true)
    end
end


function NewUserActivityMainView:tableCellUnhighlight(tab, cell)
    if cell then
        cell:setTouchScaled(false)
    end
end

function NewUserActivityMainView:tableCellTouched(tab, cell)
    local curInfo = cell:getDataInfo()
    if curInfo then
        if curInfo and curInfo.beSelect then
            return
        end
    end

    if self.curSelectIndex and self.ctrlTbl[self.curSelectIndex] then
        local oldCell = tab:cellAtIndex(self.curSelectIndex - 1)
        self.ctrlTbl[self.curSelectIndex].beSelect = false
        if oldCell then
            oldCell:setSelectState(false)
        end
    end
    self.curSelectIndex = curInfo.index

    if self.curLayer then
        self.curLayer:removeFromParent()
        self.curLayer = nil
    end
    cell:setSelectState(true)
    self.curLayer = curInfo.ctrl:createView(self.contentViewSize)
    if self.curLayer then
        self.ui.m_contentNode:addChild(self.curLayer)
        if self.curLayer.positionYInMainView then
            self.curLayer:setPositionY(self.curLayer.positionYInMainView)
        end
    end
end

function NewUserActivityMainView:getGuideNode(key)
    
end

function NewUserActivityMainView:getShowViewCellByKey(key)
    local cellIndex = -1
    local cell = nil
    if self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.guideKey == key then
                cellIndex = k - 1
                break
            end
        end
    end

    local cell
    if cellIndex >= 0 then
        cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        if not cell then
            self.ui.m_headTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
            cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        end
    end

    return cell
end

return NewUserActivityMainView
