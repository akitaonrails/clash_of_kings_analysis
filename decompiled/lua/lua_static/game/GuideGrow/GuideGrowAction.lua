---新手引导变强功能
local GuideGrowCtl = require("game.GuideGrow.GuideGrowCtl").getInstance()
local GuideGrowAction = class("GuideGrowAction", function()
    return CCTableViewCell:new() 
end)

function GuideGrowAction:create(actionIdGroup,type)
    local view = GuideGrowAction.new()
    Drequire("game.GuideGrow.GuideGrowAction_ui"):create(view, 0)
    view:registerTouch()
    view:refreshCell(actionIdGroup,type)
    return view
end

function GuideGrowAction:refreshCell( actionIdGroup ,type)
    type = tonumber(type)
    for i=1,2 do
        self.ui["m_nodeType"..i]:setVisible(type == i)
    end
    self["refreshType"..type](self,actionIdGroup)
    self.actionIdGroup = actionIdGroup
end
function GuideGrowAction:refreshType1(actionIdGroup)
    for i=1,2 do
        self.ui["m_node"..i]:setVisible(i <= #actionIdGroup)
    end
    for i,actionId in ipairs(actionIdGroup) do
        local v = GuideGrowCtl:getGuideGrowActionConfigById(actionId)
        GuideGrowCtl:setCellUI({uiPic = self.ui["m_sprIcon"..i],
        uiName = self.ui["m_lbName"..i],
        uiDesc =  self.ui["m_lbDesc"..i],
        config = v})
        local red = GuideGrowCtl:getActionRed(v.id)
        self.ui["m_sprRed"..i]:setVisible(red > 0)
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui["m_sprIcon"..i], 86, true)
       
        self:setUnlockUI(v,self.ui["m_lbUnlock"..i],self.ui["m_lbDesc"..i])
        ------------
        if  LUA_DEBUG == 1 then
            self.ui["m_lbtest"..i]:setString(v.id)
        end
    end
end
function GuideGrowAction:refreshType2(actionIdGroup)
    local actionId = actionIdGroup[1]
    local v = GuideGrowCtl:getGuideGrowActionConfigById(actionId)
        GuideGrowCtl:setCellUI({uiPic = self.ui.m_sprIcon,
        uiName = self.ui.m_lbName,
        uiDesc =  self.ui.m_lbDesc,
        config = v})
        local red = GuideGrowCtl:getActionRed(v.id)
        self.ui.m_sprRed:setVisible(red > 0)
        self:setUnlockUI(v,self.ui.m_lbUnlock)
        if  v.rewardIcon and v.rewardIcon ~= "" then
            local rewardData = {}
            for i,itemId in ipairs(string.split(v.rewardIcon,";")) do
                table.insert(rewardData,{quiz = 1 ,type = 0,itemId = itemId,extraTxt = getLang("52237014",getToolCount(itemId))})
            end
            self.ui:setTableViewDataSource("m_tbReward",rewardData)
        end
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_sprIcon, 96, true)
        --------------
        if  LUA_DEBUG == 1 then
            self.ui.m_lbtest:setString(v.id)
        end
        
end
function GuideGrowAction:isActionUnlock(v)
    --解锁条件
    local desc = ""
    local unlockCount = 0
    local lockCount = 0
    for i=1,2 do
        local unlocktype = v["unlocktype"..i]
        local para = v["para"..i]
        if unlocktype and unlocktype ~= "" then
            lockCount = lockCount + 1
            local isUnlock,text = GuideGrowCtl:getIsUnlock(unlocktype,para)
            local format = i == 2 and "" or "\n"
            desc = desc..text..format
            unlockCount = isUnlock == true and unlockCount + 1 or unlockCount
        end
    end
   
    local isUnlock = unlockCount == lockCount
    return isUnlock,desc
end
function GuideGrowAction:setUnlockUI(v,lbUnlock,lbDesc)
    local isUnlock,desc = self:isActionUnlock(v)
    lbUnlock:setString(desc)
     if lbDesc then
        lbDesc:setVisible(isUnlock)
     end
     lbUnlock:setVisible(not isUnlock)
     self.ui.m_btnGo:setVisible(isUnlock)
end
function GuideGrowAction:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_nodeType1:registerScriptTouchHandler(touchHandle)
     self.ui.m_nodeType1:setTouchEnabled(true)
     self.ui.m_nodeType1:setSwallowsTouches(false)
end


function GuideGrowAction:onTouchBegan( x,y )
    if  self.ui.m_nodeType1:isVisible() and touchInside( self.ui.m_nodeType1, x, y) then
        self.startTouchPt = cc.p(x, y)
        return true
    end
    return false

end
function GuideGrowAction:onTouchEnded(x,y)
    if not  touchInside( self.ui.m_nodeType1, x, y) then
      return
    end
    local dis = 10
	if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
		return 
	end
    for i=1,2 do
        if  self.ui["m_node"..i]:isVisible() and 
            touchInside(self.ui["m_touchArea"..i], x, y) then
            self:goGuide(i)
        end
    end
end
function GuideGrowAction:goGuide(index)
    local actionId = self.actionIdGroup[index]   
    local v = GuideGrowCtl:getGuideGrowActionConfigById(actionId)
    --是否解锁
    local isUnlock,_ = self:isActionUnlock(v)
    if not isUnlock then return end 
    CCSafeNotificationCenter:postNotification( "GuideGrowMainView_close")

    PopupViewController:call("removeAllPopupView")

    if not string.isNilOrEmpty(v.gotype_para) then
        -- 按策划要求仿的领主任务跳转处理方式
        PopupViewController:call("removeAllPopupView")
        local gotype_para = string.split(v.gotype_para, ';')
        local goType = gotype_para[1]
        local goItemId = gotype_para[2]
        local open = gotype_para[3]
        if goType == '14' then --建筑跳转
            if open and open == "1" then
                local scene = ImperialScene:call("getInstance")
                scene:call("onMoveToPosAndOpenCreate", tonumber(goItemId), true);
            else 
                CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
            end  
        elseif goType == '16' then 
            if not open then
                CCCommonUtilsForLua.jumpToTarget( goType, goItemId)
                return 
            end
            self:makeSoldiers(tonumber(goItemId),open)
        else
            CCCommonUtilsForLua.jumpToTarget(goType, goItemId)
        end
    end

    LuaScriptGuideController:getInstance():push(v.guideIndex)

    --小红点更新
    local red = GuideGrowCtl:getActionRed(actionId)
    if red > 0 then
        --点击过后小红点消失
        GuideGrowCtl:setRecordeByKey(actionId)
    end 
end
function GuideGrowAction:onClickBtnGo()
    self:goGuide(1)
end

function GuideGrowAction:onEnter()
    
end
function GuideGrowAction:onExit()
   
end


return GuideGrowAction
