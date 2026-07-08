-- @Author: yanwei
-- @Date: 2022-08-04 16:05:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-04 16:05:22
-- 首弹界面
local TutorialBossFirstPop = class('TutorialBossFirstPop', PopupBaseView)

function TutorialBossFirstPop:create(control)
    local view = TutorialBossFirstPop.new()
    local ccb = "TutorialBossFirstPop"

    if control.m_innerConfig.FirstPopCCb then 
        ccb = control.m_innerConfig.FirstPopCCb
    end
    if control.m_innerConfig.loadface ~= nil then 
        CCLoadSprite:call("loadDynamicResourceByName", control.m_innerConfig.loadface)
    end

    if control.m_innerConfig.BI then 
        if control.m_innerConfig.BI["PULLENTER"] then 
            LogController:postEventLog(control.m_innerConfig.BI["PULLENTER"])
        end 
    end 

    CCBLoadFile(ccb, view)
    if view:initView(control) then
        return view
    end
end

function TutorialBossFirstPop:initView(control)
    if not self:init(true, 1) then
        return false
    end
    --adapt
    self.m_bg:setScaleY(getWinSize().height/1136)
    registerTouchHandler(self)
    self.control = control or TutorialBossController:getInstance()
    self.m_check = self.control:getTutorialCheckKey()
    
    self.control:addBossSpine(self.control.m_innerConfig.bossSpineId,self.m_nodeSpine)
   
    --firstPop
    self.m_lblWarn:setString(getLang(self.control.m_innerConfig.firstPop["m_lblWarn"]))
    self.m_lblDesc:setString(getLang(self.control.m_innerConfig.firstPop["m_lblDesc"]))


    self.m_lblCheck:setString(getLang('52567036'))
    CCCommonUtilsForLua:setButtonTitle(self.m_gotoBtn, getLang('52567037'))
    return true
end

function TutorialBossFirstPop:updateCheck()
    self.m_selectSpr:setVisible(self.m_check == '1')
end

function TutorialBossFirstPop:onTouchBegan(x, y)
    if not isTouchInsideVis(self.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function TutorialBossFirstPop:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:onClickClose()
end

function TutorialBossFirstPop:onClickCheck()
    if self.m_check == '1' then
        self.m_check = '0'
    else
        self.m_check = '1'
    end
    self.control:setTutorialCheckKey(self.m_check)
    self:updateCheck()
end

function TutorialBossFirstPop:onClickGoto()
    self.control:openView()
    self:onClickClose()
end

function TutorialBossFirstPop:onClickClose()
    self:call("closeSelf")
end

return TutorialBossFirstPop