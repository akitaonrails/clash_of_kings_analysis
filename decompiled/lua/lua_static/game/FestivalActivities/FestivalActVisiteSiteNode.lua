------------------
----拜访古迹活动界面----
------------------

local FestivalActVisiteSiteNode = class('FestivalActVisiteSiteNode', cc.Node)

local default_ccb_ui = 'game.FestivalActivities.FestivalActVisiteSiteNode_ui'

function FestivalActVisiteSiteNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName", "visiteSite_face")
   
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
	 self.actId = actId
    self.controller = require('game.FestivalActivities.FestivalActVisiteSiteCtr').getInstance()
	self:initBase()
	
end

function FestivalActVisiteSiteNode:create(actId, ccb_ui)
    local node = FestivalActVisiteSiteNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActVisiteSiteNode:initNode()
    return true
end

function FestivalActVisiteSiteNode:initBase()
    self.controller:reqData(self.actId)
    self.controller:reqRank(self.actId)
end



function FestivalActVisiteSiteNode:refreshUI()
 
  -- local visit = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
  -- visit = visit == "" and 0 tonumber(visit)
   self.ui.m_lbleftCount:setString(getLang("9461154",self.controller.todayLeftCount))
   
   for i=1,4 do
      self.ui["m_node"..i]:setVisible(self.controller.siteData[i] ~= nil)
      if self.controller.siteData[i] then
        local siteData = self.controller.siteData[i]
          --从配置中取
       
        local desc = self.controller:getSiteDesc(siteData.cityIndex)
        self.ui["m_nodebg"..i]:removeAllChildren()
        self.ui["m_nodebg"..i]:addChild(CCLoadSprite:call("createSprite",desc.pic..".png"))
       
        if self.controller.picScale and self.controller.picScale[1] then
           self.ui["m_nodebg"..i]:setScale(tonumber(self.controller.picScale[1]))
        end
        self.ui["m_nodeExtra"..i]:removeAllChildren()
        self.ui["m_nodeExtra"..i]:addChild(CCLoadSprite:call("createSprite",desc.extraPic))

        if siteData.rank < 4 then
            local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
            local rankPic = string.split(para2,",")
            -- rankPic = {"Alliance_Ranking2.png","Alliance_Ranking3.png","Alliance_Ranking4.png"}
            local rankFrame = CCLoadSprite:call("getSF", rankPic[ siteData.rank])
            if rankFrame then
                 self.ui["m_sprRank"..i]:setSpriteFrame(rankFrame)
            end
        end
        self.ui["m_sprRankBg"..i]:setVisible(siteData.rank < 4 and siteData.rank > 0)
        self.ui["m_sprRank"..i]:setVisible(siteData.rank < 4 and siteData.rank > 0)

        self.ui["m_lbName"..i]:setString(siteData.name)
        self.ui["m_lbHot"..i]:setString(getLang("112139")..":"..siteData.lastHot)
        self.ui["m_lbHotToday"..i]:setString(getLang("112138")..":"..siteData.todayHot)

        self.ui["m_lbHotRate"..i]:setString("x"..siteData.hotRate)
        self.ui["m_lbHotRate"..i]:setPositionX(self.ui["m_lbHotToday"..i]:getPositionX() + self.ui["m_lbHotToday"..i]:getContentSize().width*1.5)
        
        self.ui["m_btnGo"..i]:setVisible(self.controller.todayLeftCount > 0)
        self.ui["m_nodeExplore"..i]:setVisible(self.controller.todayLeftCount <= 0)

        self.ui["m_btnbox"..i]:setVisible(siteData.rewardboxNum > 0)

        self.ui["m_sprTimeBox"..i]:setVisible(siteData.todayBoxNum > 0)
        self.ui["m_lbBoxTime"..i]:setVisible(siteData.todayBoxNum > 0)

        self.ui["m_lbBox"..i]:setString("x"..siteData.todayBoxNum)
        self.ui["m_lbBoxLast"..i]:setString("x"..siteData.rewardboxNum)

      end

   end
   self.ui.m_btnShare:setEnabled(self.controller.shareEndTime <= getTimeStamp())
   if self.controller.shareEndTime > getTimeStamp() then
        if self.entry1 then
           self:getScheduler():unscheduleScriptEntry(self.entry1)
           self.entry1 = nil
        end   
       self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
       self:onUpdateTime(self.entry1,self.controller.shareEndTime,self.ui.m_lbTime,self.ui.m_btnShare)
           end, 1, false))
       self:onUpdateTime( self.entry1,self.controller.shareEndTime,self.ui.m_lbTime,self.ui.m_btnShare)

   end

   if self.controller.boxEndTime > getTimeStamp() then
        if self.entry2 then
           self:getScheduler():unscheduleScriptEntry(self.entry2)
           self.entry2 = nil
        end 
        local  function updateBoxTime( ... )
            -- body
            for i=1,4 do
               if self.controller.siteData[i] then
                  self:onUpdateTime(self.entry2,self.controller.boxEndTime,  self.ui["m_lbBoxTime"..i])
               end
            end

        end
        self.entry2 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                  updateBoxTime()   
           end, 1, false))
        updateBoxTime()

    end
     
end

function FestivalActVisiteSiteNode:onUpdateTime(entry,endTime,label,ctrlBtn)
    local leftTime = endTime - getTimeStamp()
    if leftTime > 0 then
       label:setString(CC_SECTOA(leftTime))
    else
       
        self:getScheduler():unscheduleScriptEntry(entry)
        entry = nil
        label:setString(getLang("")) 
        if ctrlBtn then
            ctrlBtn:setEnabled(true)
        end       
    end
end


function FestivalActVisiteSiteNode:onEnter()
    registerScriptObserver(self, self.refreshUI, 'FestivalActVisiteSiteNode_refresh')    
end
function FestivalActVisiteSiteNode:onExit()
    unregisterScriptObserver(self, 'FestivalActVisiteSiteNode_refresh')
    if self.entry2 then
        self:getScheduler():unscheduleScriptEntry(self.entry2)
        self.entry2 = nil
    end

    if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end 
      
end
function FestivalActVisiteSiteNode:onClickGo( pSender, event )
    -- body
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 and tag > 4 then return end
    local point = self.controller.siteData[tag].cityIndex
   
    CCCommonUtilsForLua.jumpToTarget(11,self.controller.siteData[tag].cityIndex)
    -- self.controller:popMapVisiteSitePopView(point)
    
end
function FestivalActVisiteSiteNode:onClickExplore( pSender, event )
       -- body
      self:onClickGo( pSender, event)
end
function FestivalActVisiteSiteNode:onBtnBoxClick( pSender, event)
    local tag = tolua.cast(pSender,"cc.Node"):getTag()
    if tag < 1 and tag > 4 then return end

    self.controller:reqReward(self.actId,self.controller.siteData[tag].cityId)
end


function FestivalActVisiteSiteNode:onClickBtnGo(...)
    PopupViewController:call("forceClearAll", true)
    if SceneController:call("getCurrentSceneId") ~= 11 then
        SceneController:call("gotoScene", 11)
    end
end

function FestivalActVisiteSiteNode:onClickDetailBtn()   
    local data = {}
    data.title = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")
    --data.title  = "190371|681675|681676|681677;681678;681679;681680"
    data.rewardIds = self.controller.rewardIds
    
    local view = Drequire("game.FestivalActivities.FestivalActVisiteSiteRewardView"):create(data)
    PopupViewController:addPopupView(view)

end
function FestivalActVisiteSiteNode:onBtnRankClick( ... )
    -- body
   
     local view = Drequire("game.FestivalActivities.FestivalActVisiteSiteRankView"):create(self.controller.rankData)
    PopupViewController:addPopupView(view)
   
end
function FestivalActVisiteSiteNode:onClickShare()
    self.controller:reqShare(self.actId)

end




return FestivalActVisiteSiteNode
