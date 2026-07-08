-- 十一周年新兵种界面
local Anniversary11NewArmyMainView = class("Anniversary11NewArmyMainView",
    function()
        return PopupBaseView:create()
    end
)
Anniversary11NewArmyMainView.__index = Anniversary11NewArmyMainView
local Anniversary11NewArmyCtl = require("game.anniversary11.Anniversary11NewArmyCtl").getInstance()

function Anniversary11NewArmyMainView:create(params)
    local view = Anniversary11NewArmyMainView.new(params)
    local path = "game.anniversary11.Anniversary11NewArmyMainView_ui"
    -- Drequire(path):create(view, 8)
    GlobalDataCtr.LoadLayerByCokPayment(path,view,3,GlobalDataCtr.getContentSizeByCokPayment(view),5,"m_RootNode")
    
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
function Anniversary11NewArmyMainView:ctor(params)
    self.initParams = params
end

function Anniversary11NewArmyMainView:initView()
    if self:init(true, 0) == false then
		Dprint("Anniversary11NewArmyMainView init error")
    	return false
	end
    self.ctrlTbl = Anniversary11NewArmyCtl:getAvailableCtrlTbl()
    if table.isNilOrEmpty(self.ctrlTbl) then
    	return false
	end
    
    self.ui.m_pNodeBgAtion:setVisible(false)
    self:registerTouchFuncs()
    self:setHDPanelFlag(true)
    --self:initTopLightAnim()
    self.contentViewSize = self.ui.m_contentNode:getContentSize()
      gNotifierCenter:listen("playBgAction", self.playBgAction, self)
    self:initHeadTableView()
    
     
    return true
end

function Anniversary11NewArmyMainView:initTopLightAnim()
    local anim = utils.createSpineAnimation("sk_Anni11NAFestiveLights.atlas", "skinparticle/sk_Anni11NAFestiveLights.json")
    if anim then
        self.ui.m_topLightAnim:addChild(anim)
        anim:setAnimation(0, "animation", true)
    end
end 

function Anniversary11NewArmyMainView:onControlButton17()
    Dprint("")
end 
function Anniversary11NewArmyMainView:playBgAction()

     LogController:postEventLog("BI_BG_EFFECT_ACTION", {uid=PlayerInfoController:getUid(), time=getTimeStamp()})
     local anim = utils.createSpineAnimation("sk_Anni11NABgAction.atlas", "skinparticle/sk_Anni11NABgAction.json")
     if anim then
        --anim:setAnchorPoint()
        anim:setPosition(cc.p(320,651))
        if self.contentViewSize.height < 1092 then 
            local height =  651 - (1092 -self.contentViewSize.height)
             anim:setPosition(cc.p(320,height))
        end

         
        self.ui.m_pNodeBgAtion:addChild(anim)
        self.ui.m_pNodeBgAtion:setVisible(true)
        local function spineEventComplete(event)
          anim:unregisterSpineEventHandler(spEventType.SP_ANIMATION_COMPLETE)
          anim:removeFromParent()
          self.ui.m_pNodeBgAtion:setVisible(false)
        end
        anim:registerSpineEventHandler(function(event) spineEventComplete(event) end, spEventType.SP_ANIMATION_COMPLETE)

        anim:setAnimation(0, "animation", false)
     end
end 
function Anniversary11NewArmyMainView:onEnter()
    UIComponent:call("showPopupView", 1)
    UIComponent:call("hideReturnBtn")
    local titleName = Anniversary11NewArmyCtl:getActName()
    self.ui.m_labelTitle:setString(titleName)
    GlobalDataCtr.setGoldButtonByBullionPaymement(true)
    registerScriptObserver(self, self.initHeadTableView, "Anniversary11NewArmyMainView:initHeadTableView")
    gNotifierCenter:listen("PlotCheckin_activity_goto", self.ActivityJump, self)
  
end

function Anniversary11NewArmyMainView:onExit()
    GlobalDataCtr.setGoldButtonByBullionPaymement(false)
    
    self:stopAllActions()
    CCSafeNotificationCenter:call("postNotification", MSG_UPDATE_ANNI11_TIP_COUNT_MAIN_A)
    unregisterScriptObserver(self, "Anniversary11NewArmyMainView:initHeadTableView")
    gNotifierCenter:ignore("PlotCheckin_activity_goto", self.ActivityJump, self)
    
end

function Anniversary11NewArmyMainView:onCleanup()
    GlobalDataCtr.setViewCokPaymentNoConsize(false)
     gNotifierCenter:ignore("playBgAction", self.playBgAction, self)
end

function Anniversary11NewArmyMainView:onTouchBegan(x, y)
end

function Anniversary11NewArmyMainView:onTouchMoved(x, y)
end

function Anniversary11NewArmyMainView:onTouchEnded(x, y)
end

function Anniversary11NewArmyMainView:onClickBtnBack()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	PopupViewController:call("removePopupView", self)
end

function Anniversary11NewArmyMainView:getFirstShowViewCell( )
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
-- 活动跳转
function Anniversary11NewArmyMainView:ActivityJump(activityId)
    local cell = self:getGotoShowViewCell(activityId)
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function Anniversary11NewArmyMainView:getGotoShowViewCell(activityId)
    local cellIndex = 0
    if activityId and self.ctrlTbl then
        for k,v in pairs(self.ctrlTbl) do 
            if v and v.key == activityId then 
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

function Anniversary11NewArmyMainView:initHeadTableView()
    self.curSelectIndex = nil
    self.curLayer = nil
  
    self.ui:setTableViewDataSource("m_headTableView", self.ctrlTbl)
    local cell = self:getFirstShowViewCell()
    if cell then 
        self:tableCellTouched(self.ui.m_headTableView, cell)
    end
end

function Anniversary11NewArmyMainView:tableCellHighlight(tab, cell)
    if cell then
        cell:setTouchScaled(true)
    end
end

function Anniversary11NewArmyMainView:tableCellUnhighlight(tab, cell)
    if cell then
        cell:setTouchScaled(false)
    end
end

function Anniversary11NewArmyMainView:tableCellTouched(tab, cell)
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

function Anniversary11NewArmyMainView:getShowViewCellByKey(key)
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
    -- dump(cellIndex, "Anniversary11NewArmyMainView:getShowViewCellByKey cellIndex is: ")
    local cell
    if cellIndex >= 0 then
        cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        if not cell then
            self.ui.m_headTableView:setContentOffset(cc.p(-142*(cellIndex+1-3),0))
            cell = self.ui.m_headTableView:cellAtIndex(cellIndex)
        end
    end
    -- dump(cell, "Anniversary11NewArmyMainView:getShowViewCellByKey cell is: ")
    return cell
end

return Anniversary11NewArmyMainView

