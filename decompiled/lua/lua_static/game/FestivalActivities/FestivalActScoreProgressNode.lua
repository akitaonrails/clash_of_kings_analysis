------------------
----积分进度活动界面----
------------------

local FestivalActScoreProgressNode = class('FestivalActScoreProgressNode', cc.Node)

local default_ccb_ui = 'game.FestivalActivities.FestivalActScoreProgressNode_ui'

function FestivalActScoreProgressNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "scoreProgress_face")
   
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller = require('game.FestivalActivities.FestivalActScoreProgressCtr').getInstance()
	self:initBase()
	self.controller:reqData(actId)
end

function FestivalActScoreProgressNode:create(actId, ccb_ui)
    local node = FestivalActScoreProgressNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActScoreProgressNode:initNode()
    return true
end

function FestivalActScoreProgressNode:initBase()
	
    local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
    --local para2= "681653"
    self.ui.m_lbDesc:setString(getLang(para2))
	self.ui.m_sprBg:setPreferredSize(cc.size(250,self.ui.m_lbDesc:getContentSize().height*1.5))
end



function FestivalActScoreProgressNode:refreshUI()
   
    ---创建进度
    local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    --local para1 = "681655;681656;681657"
    local title = string.split(para1,";")
    for i=1,2 do
         self.ui["m_progressNode"..i] :setVisible(self.controller.scoreData[i] ~= nil)
        if self.controller.scoreData[i] then
            local progressBarSize = self.ui["m_progressNode"..i]:getContentSize()
            local viewWidth = progressBarSize.width - 60
           
           self["progressView"..i] =
                createACommonProgressView(
                self.controller.scoreData[i].award,
                self.controller.scoreData[i].curScore,
                function(one)
                   self.controller:reqReward(self.actId, self.controller.scoreData[i].type,one.target)
                end,
                viewWidth
            )
            if  self["progressView"..i] then
                self.ui["m_progressNode"..i]:removeAllChildren()
                self["progressView"..i]:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
                self.ui["m_progressNode"..i]:addChild(self["progressView"..i])
            end

            local titlestr = title[self.controller.scoreData[i].type] and getLang(title[self.controller.scoreData[i].type]) or ""
            self.ui["m_lbTitle"..i]:setString(titlestr)
        end
    end
  
   if not self.animation then
        self.animation = self:addAnimation()
        if  self.animation then
            self.ui.m_nodeAni:removeAllChildren()
           self.ui.m_nodeAni:addChild(self.animation)
        end
   end
   self.ui.m_lbMyScore:setString(getLang("681664",self.controller.myScore))

  self.controller.isFirstEnter = false

   -- local dict = CCDictionary:create()
   -- dict:setObject(CCString:create(self.actId), "activityId")
   -- CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end
function FestivalActScoreProgressNode:addAnimation( )
    -- body

    local para3= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para3")
    --local para3 = "SuperCamp_face;sk_SuperCamp_face_out.json;sk_SuperCamp_face_out.atlas;dj;0,50;1;skinparticle/"
    local data = string.split(para3,";")
    CCLoadSprite:call("loadDynamicResourceByName", data[1])
    if next(data) ==nil or #data < 6 then return end
    local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = dpath .. data[7]..data[2] 
    local atlas = dpath .. data[3] 
  
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)
        
        if animationObj then          
            animationObj:setAnimation(0, data[4], true)
            local pos = string.split(data[5],",")
            animationObj:setPosition(cc.p(tonumber(pos[1]),tonumber(pos[2])))
            animationObj:setScale(tonumber(data[6]))
            return animationObj
        end
    end
    
    return nil

end

function FestivalActScoreProgressNode:onEnter()
    registerScriptObserver(self, self.refreshUI, 'FestivalActScoreProgressCtr_refresh')    
end
function FestivalActScoreProgressNode:onExit()
    unregisterScriptObserver(self, 'FestivalActScoreProgressCtr_refresh')
      
end




function FestivalActScoreProgressNode:onClickBtnGo(...)
    PopupViewController:call("forceClearAll", true)
    if SceneController:call("getCurrentSceneId") ~= 11 then
        SceneController:call("gotoScene", 11)
    end
end

function FestivalActScoreProgressNode:onClickBtnInfo()   
     local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang('681659'))
    PopupViewController:addPopupView(view)
   
end
function FestivalActScoreProgressNode:onClickBtnDesc( ... )
    -- body
    local view = Drequire("game.WelfareIntegrate.godGift.GodGiftHelpRuleView"):create({title = "681023",desc = "681661",xmlName = "activity_score_process"})
    PopupViewController:addPopupView(view)
end


return FestivalActScoreProgressNode
