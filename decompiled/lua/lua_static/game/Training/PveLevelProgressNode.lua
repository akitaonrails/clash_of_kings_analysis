
local PveStarDetailView = class("PveStarDetailView", 
    function() 
        return PopupBaseView:create() 
    end
)

function PveStarDetailView:create()
    MyPrint("-------call PveStarCell:create -----")
    local view = PveStarDetailView.new()
    if view:initBase() == true then
        return view
    end
    return nil
end

function PveStarDetailView:initBase() 
    if self:init(true, 0) == false then
        return false    
    end
    local proxy = cc.CCBProxy:create()
    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(winSize)
    self:setIsHDPanel(true)
    local ccbiURL = ""
    ccbiURL = "ccbi/HeroPveStarDetailView.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveStarCell loadccb error")
        return false
    end
    self:addChild(nodeccb)

    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
    self:setInfo()
    return true
end

function PveStarDetailView:setInfo( ... )
    local level  = PveController:getInstance().levelIndex
    local progress = PveDataController:getInstance():getNowProgressTerm(level)
    local score  = PveDataController:getInstance():geLevelScore(level)
    local tmpstr = PveDataController:getInstance():getLevelBaseScore(level)
    dump(tmpstr,"refreshProGress")
    local tmp_progress =  string.split(progress, ";")
    if tmpstr == nil then 
        return 
    end
    local tmp = string.split(tmpstr, ";")
    local star1 = tmp[1]
    local star2 = tmp[2]
    local star3 = tmp[3]
    self.m_titleLabel1:setString(getLang("4502055"))
    self.m_titleLabel2:setString(getLang("4502056"))
    self.m_numLabel1:setString(tostring(star1))
    self.m_numLabel2:setString(tostring(star2))
    self.m_numLabel3:setString(tostring(star3))
    CCCommonUtilsForLua:setButtonTitle(self.m_okButton, getLang("110031"))

    self.m_noSprite1:setVisible(true)
    self.m_noSprite2:setVisible(true)
    self.m_noSprite3:setVisible(true)
    if score >= star1 and score < star2 then 
        self.m_yesSprite1:setVisible(true)
        self.m_noSprite1:setVisible(false)
    elseif score >= star2 and score < star3 then 
        self.m_yesSprite1:setVisible(true)
        self.m_noSprite1:setVisible(false)
        self.m_yesSprite2:setVisible(true)
        self.m_noSprite2:setVisible(false)
    elseif score >= star3  then 
        self.m_yesSprite1:setVisible(true)
        self.m_noSprite1:setVisible(false)
        self.m_yesSprite2:setVisible(true)
        self.m_noSprite2:setVisible(false)
        self.m_yesSprite3:setVisible(true)
        self.m_noSprite3:setVisible(false)
    end

    self.m_titleLabel:setString(getLang("102271"))
    self.m_des_now:setString(getLang("4502057"))
    self.m_desLabel2:setString(getLang("4502004"))
    self.m_desNumLabel1:setString(tostring(score))
    self.m_desNumLabel2:setString(tostring(math.floor(score * 100/star3)).."%")
end

function PveStarDetailView:onOkButtonClick( ... )
     PopupViewController:call("removePopupView",self)
end
-----------------------------------------------------------------------------------------
PveStarCell = class("PveStarCell", 
    function() 
        return CCNode:create() 
    end
)

PveStarCell.__index = PveStarCell
function PveStarCell:create()
    MyPrint("-------call PveStarCell:create -----")
    local view = PveStarCell.new()
    if view:initBase() == true then
        return view
    end
    return nil
end

function PveStarCell:initBase() 
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveCommonProgressStarCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveStarCell loadccb error")
        return false
    end
    self.m_starSprite:setVisible(false)
    self:addChild(nodeccb)
    return true
end

function PveStarCell:setLight( light)
     self.m_starSprite:setVisible(light)
end

------------------------------------------------------------------------------

local PveLevelProgressNode = class("PveLevelProgressNode", 
	function() 
		return CCNode:create() 
	end
)

PveLevelProgressNode.__index = PveLevelProgressNode
local PveDataController = require("game.Training.PveDataController")
local PveController = require("game.Training.PveController")
function PveLevelProgressNode:create(parent,m_titleTxt)
	MyPrint("-------call PveLevelProgressNode:create -----")
	local view = PveLevelProgressNode.new()
	if view:initBase(parent,m_titleTxt) == true then
		return view
	end
	return nil
end

function PveLevelProgressNode:initBase(parent,m_titleTxt)
    self:setContentSize(CCSize(0,0))
    local proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/PveCommonProgressCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
        MyPrint("PveMainBoxlist loadccb error")
        return false
    end
    self:addChild(nodeccb)
    if  CCCommonUtilsForLua:isIosAndroidPad() then 
        self:setScale(2.4)
    end
    self.m_progresslbl:setString(_lang_2("4502008",0,1))
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end

    for i = 1,3,1 do 
         self["m_starAni" ..tostring( i ) ] = PveStarCell:create()
         self["m_starNode" ..tostring( i ) ]:addChild(self["m_starAni" ..tostring( i ) ])
    end
    self:registerScriptHandler(onNodeEvent)
    parent:addChild(self)
    self:initProgress()
    self:refreshProGress()

    if m_titleTxt ~= nil then
       
        local tag = 1234
        m_titleTxt:setVisible(false)
        local x = m_titleTxt:getPositionX()
        local y = m_titleTxt:getPositionY()
        self.title = cc.Label:createWithSystemFont(_lang_1("164854",tostring(PveController:getInstance().levelIndex)), "Helvetica", 25, cc.size(0.0,0))
        self.title:setColor(cc.c3b(255, 220, 160))
        m_titleTxt:getParent():removeChildByTag(tag)
         MyPrint("PveLevelProgressNode setTitle xxxx222 x=",x,"y ",y)
        m_titleTxt:getParent():addChild(self.title,10000)
        self.title:setPosition(cc.p(x,y))
        self.title:setTag(tag)
    end
    if self.m_buffBtn ~= nil then 
        local winSize = cc.Director:getInstance():getIFWinSize()
        self.m_buffBtn:setPositionX(winSize.width/2 - 50)
    end
    return true
end

function PveLevelProgressNode:initProgress( ... )
    self.m_scale_final = 0.001
    self.m_scale_now   = 0.001
    self.m_scale_v = 1
    self.satr1_radio = 0.2
    self.satr2_radio = 0.6
    self.satr3_radio = 1
    self.m_proSprite:setScaleX(0.01)
end

function PveLevelProgressNode:refreshProGress( ref,showAni)
    local level  = PveController:getInstance().levelIndex
    local progress = PveDataController:getInstance():getNowProgressTerm(level)
    local score  = PveDataController:getInstance():geLevelScore(level)
    local tmpstr = PveDataController:getInstance():getLevelBaseScore(level)
    dump(progress,"progress")
    local tmp_progress =  string.split(progress, ";")
    if tmp_progress == nil or #tmp_progress < 2 then 
        self.m_progresslbl:setString(_lang_2("4502008",0,1)) 
    else
        self.m_progresslbl:setString(_lang_2("4502008",tmp_progress[1],tmp_progress[2])) 
    end 
    if tmpstr == nil then 
        return 
    end
    local tmp = string.split(tmpstr, ";")
    local star1 = tonumber(tmp[1])
    local star2 = tonumber(tmp[2])
    local star3 = tonumber(tmp[3])
    MyPrint("star1",star1,"star2",star2,"star3",star3)
    local total = star3
    local now = tonumber(score)
    local scale = now/total
    MyPrint("starScale ",scale)
    if scale >= 1 then 
        scale = 1
    end
    self.satr1_radio = star1/total
    self.satr2_radio = star2/total
    local x1 = 450 * self.satr1_radio
    local x2 = 450 * self.satr2_radio
    -- self.m_starNode1:setPositionX(x1)
    -- self.m_starNode2:setPositionX(x2)
    if now < star1 then 
        self.m_starAni1:setLight(false)
        self.m_starAni2:setLight(false)
        self.m_starAni3:setLight(false)
    elseif now > star1 and now < star2 then 
        self.m_starAni1:setLight(true)
        self.m_starAni2:setLight(false)
        self.m_starAni3:setLight(false)
    elseif now > star2 and now < star3  then 
        self.m_starAni1:setLight(true)
        self.m_starAni2:setLight(true)
        self.m_starAni3:setLight(false)
    elseif now >= star3 then 
        self.m_starAni1:setLight(true)
        self.m_starAni2:setLight(true)
        self.m_starAni3:setLight(true)
    end
    self.star1 = star1
    self.star2 = star2
    self.star3 = star3

    self.m_scale_final = scale
    self.m_scale_v = self.m_scale_final - self.m_scale_now
    if showAni == nil or not showAni then 
        self.m_proSprite:setScaleX(scale)
    end
    self:doScoreRiseAni()
end

function PveLevelProgressNode:doScoreRiseAni( ... )
    MyPrint("PveLevelProgressNode:doScoreRiseAni ",self.m_entryId)
    if self.m_entryId then
        self.m_scale_now = self.m_scale_final
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.05, false)
end

function PveLevelProgressNode:update(dt)
    local scale = self.m_scale_v * dt + self.m_proSprite:getScaleX()
    self.m_scale_now = scale
    if self.m_scale_now < 1 then 
        self.m_proSprite:setScaleX(self.m_scale_now)
    else
        self.m_proSprite:setScaleX(1)
    end
    if self.m_scale_now  >= self.satr1_radio and self.m_scale_now  < self.satr2_radio then
        self:doBeatStar(self.m_starSprite1)
    elseif self.m_scale_now  >=  self.satr2_radio and self.m_scale_now  < self.satr3_radio then 
        self:doBeatStar(self.m_starSprite2)
    elseif self.m_scale_now  >=  self.satr3_radio then 
        self:doBeatStar(self.m_starSprite3)
    end
    if self.m_scale_now - self.m_scale_final > self.m_scale_v * dt then --结束
        self.m_scale_now = self.m_scale_final
        self.m_proSprite:setScaleX(self.m_scale_now)
        if self.m_entryId then
            self.m_scale_now = self.m_scale_final
            cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
            self.m_entryId = nil 
        end
    end

end

function PveLevelProgressNode:doBeatStar(starSprite)
    local tag = 1234
    if starSprite == nil then 
        MyPrint("starSprite is nil ")
        return
    end
    if starSprite:getActionByTag(tag) ~= nil then 
        MyPrint("the action is running")
    end
    MyPrint("PveLevelProgressNode~~~",starSprite)
    local action = cc.Sequence:create(cc.ScaleTo:create(0.1, 1.5), cc.ScaleTo:create(0.1, 0.8),cc.ScaleTo:create(0.1, 1.2),cc.ScaleTo:create(0.1, 1.2))
    action:setTag(tag)
    starSprite:runAction(action)
end

function PveLevelProgressNode:onEnter()
    PveController:getInstance().m_isInFight = true
    MyPrint("PveLevelProgressNode:onEnter")
    local function refreshScore(ref)
        self:refreshProGress(ref)
    end
    local handler = self:registerHandler(refreshScore)
    local function doRiseStarAni(ref)
        self:refreshProGress(ref,true)
        self:doScoreRiseAni()
    end
    local handler2 = self:registerHandler(doRiseStarAni)
    CCSafeNotificationCenter:registerScriptObserver(self,handler,"MsgRefreshScore") 
    CCSafeNotificationCenter:registerScriptObserver(self,handler2,"MsgRiseStarAniInBattle") 
end

function PveLevelProgressNode:onExit()
    MyPrint("PveLevelProgressNode:onExit")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgRefreshScore")  
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MsgRiseStarAniInBattle")  
    if self.m_entryId then
        self.m_scale_now = self.m_scale_final
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    PveController:getInstance().m_isInFight = false
end


function PveLevelProgressNode:onClickInfo2( )
    YesNoDialog:show(_lang_3("4502044",self.star1,self.star2,self.star3)) 
end

function PveLevelProgressNode:onStarClick( ... )
    local view = PveStarDetailView:create()
    PopupViewController:call("addPopupView", view)
end

function PveLevelProgressNode:onClickBuff( )
    MyPrint("PveLevelProgressNode:onClickBuff")
    local view = Drequire("game.Training.PveBuffInfoView"):create(PveController:getInstance().levelIndex)
    PopupViewController:call("addPopupView", view)
end

return PveLevelProgressNode