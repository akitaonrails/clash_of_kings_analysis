-- 十一周年界面
local Anniversary11MainView = class("Anniversary11MainView",
    function()
        return PopupBaseView:create()
    end
)
Anniversary11MainView.__index = Anniversary11MainView
local Anniversary11Ctl = require("game.anniversary11.Anniversary11Ctl").getInstance()

function Anniversary11MainView:create(params)
    local view = Anniversary11MainView.new(params)
    local path = "game.anniversary11.Anniversary11MainView_ui"
    GlobalDataCtr.LoadLayerByCokPayment(path,view,3,GlobalDataCtr.getContentSizeByCokPayment(view),0,"m_RootNode")
    
    if view:initView() then
        return view
    end
  	return ret
end

-- params
-- { 
--    firstViewKey="key_of_view", --要显示的view的key 
--    orientationCard="id_of_card", --月卡切页所需要定位的月卡ID
-- }
function Anniversary11MainView:ctor(params)
    self.initParams = params
end

function Anniversary11MainView:initView()
    if self:init(true, 0) == false then
		Dprint("Anniversary11MainView init error")
    	return false
	end
    self.ctrlTbl = Anniversary11Ctl:getAvailableCtrlTbl()
    if table.isNilOrEmpty(self.ctrlTbl) then
    	return false
	end
    
    self:registerTouchFuncs()
    self:setHDPanelFlag(true)
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
    self:initHeadTableView()
    return true
end

function Anniversary11MainView:onEnter()
    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
    local titleName = Anniversary11Ctl:getActName()
    self.ui.m_labelTitle:setString(titleName)
    GlobalDataCtr.setGoldButtonByBullionPaymement(true)
    registerScriptObserver(self, self.initHeadTableView, "Anniversary11MainView:initHeadTableView")
end

function Anniversary11MainView:onExit()
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)

    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    unregisterScriptObserver(self, "Anniversary11MainView:initHeadTableView")
end

function Anniversary11MainView:onCleanup()
    GlobalDataCtr.setViewCokPaymentNoConsize(false)
end

function Anniversary11MainView:onTouchBegan(x, y)
end

function Anniversary11MainView:onTouchMoved(x, y)
end

function Anniversary11MainView:onTouchEnded(x, y)
end

function Anniversary11MainView:onClickBtnBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function Anniversary11MainView:getFirstShowViewCell( )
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

function Anniversary11MainView:initHeadTableView()
    self.curSelectIndex = nil
    self.curLayer = nil
  
    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)
    local cell = self:getFirstShowViewCell()
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function Anniversary11MainView:tableCellHighlight(tab, cell)
    if cell then
        cell:setTouchScaled(true)
    end
end

function Anniversary11MainView:tableCellUnhighlight(tab, cell)
    if cell then
        cell:setTouchScaled(false)
    end
end

function Anniversary11MainView:tableCellTouched(tab, cell)
    local curInfo = cell:getDataInfo()
    if curInfo then
        if curInfo and curInfo.beSelect then
            return
        end
        if FunOpenController:isUnlock(curInfo.key, true) == false then
            return
        end
    end
    if self.curSelectIndex and curInfo and self.curSelectIndex ~= curInfo.index then
        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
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
    if curInfo.ctrl.checkOpenCokPayment and curInfo.ctrl:checkOpenCokPayment() then
        local size = cc.size(self.contentViewSize.width, self.contentViewSize.height - 75)
        self.curLayer = curInfo.ctrl:createView(size)
    else
        self.curLayer = curInfo.ctrl:createView(self.contentViewSize)
    end
    if self.curLayer then
        local openCokPayment = false
        if curInfo.ctrl.checkOpenCokPayment then
            openCokPayment = curInfo.ctrl:checkOpenCokPayment()
        end
        GlobalDataCtr.setViewCokPayment(openCokPayment,{
            offestY = 75,
            rootNode = self.ui.m_RootNode
        })
        local posY = openCokPayment and -75 or 0
        self.ui.m_RootNode:setPositionY(posY)

        self.ui.m_contentNode:addChild(self.curLayer)
        if self.curLayer.positionYInMainView then
            self.curLayer:setPositionY(self.curLayer.positionYInMainView)
        end
    end
end

function Anniversary11MainView:getShowViewCellByKey(key)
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
    -- dump(cellIndex, "Anniversary11MainView:getShowViewCellByKey cellIndex is: ")
    local cell
    if cellIndex >= 0 then
        cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        if not cell then
            self.ui.m_headTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
            cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        end
    end
    -- dump(cell, "Anniversary11MainView:getShowViewCellByKey cell is: ")
    return cell
end

return Anniversary11MainView

