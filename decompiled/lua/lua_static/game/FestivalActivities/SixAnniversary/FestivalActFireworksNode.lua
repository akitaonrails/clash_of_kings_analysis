--烟花界面
local FestivalActFireworksNode = class("FestivalActFireworksNode", cc.Node)

function FestivalActFireworksNode:ctor(actId, ccb_ui)
    CCLoadSprite:call("loadDynamicResourceByName","Fireworks_face")
	ccb_ui = ccb_ui or "game.FestivalActivities.SixAnniversary.FestivalActFireworksNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.SixAnniversary.FestivalActFireworksCtr").getInstance()
	self.actId = actId
  self.piece = {}
end

function FestivalActFireworksNode:create(actId, ccb_ui)
	local node = FestivalActFireworksNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActFireworksNode:initNode( )

    local pic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
    --pic = "yanhua.png"
    local bgPic = CCLoadSprite:call("getSF",pic) and pic or "activity_ad_beiyong.png"
    local bg = CCLoadSprite:createSprite(bgPic)
    CCCommonUtilsForLua:setSpriteMaxSize(bg, 560, false)
    self.ui.m_bgNode:removeAllChildren()
    self.ui.m_bgNode:addChild(bg)

  self.rewardPool = string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2"),";")

  
  self.selectNode = Drequire("game.FestivalActivities.SixAnniversary.FestivalActBatchSelectNode"):create({maxNum = 1 ,minNum = 0, changeVCallback = function (num)
        self.ui.m_btn1:setEnabled(num > 0)
    end
  })
  
  if self.selectNode then
      self.ui.m_nodeSelectNode:addChild(self.selectNode)
  end
  self.helpDialog = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
  self.ui.m_btnHelp:setVisible(self.helpDialog ~= "")
 
  local itemId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para6") 
  itemId = itemId == "" and "215845" or itemId
  self.ui.m_nodeItem:removeAllChildren()
  LibaoCommonFunc.createItemInfoShow({type = 0,itemId = itemId}, self.ui.m_nodeItem, 88, nil, nil, nil, true)
  self.ui.m_nodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

  local params = {}
  params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
  params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
  params.isCreateNewParNode = true
  params.scale =1
  self.ui.m_nodeEffect:addChild( createParticlesNode(params))

  
  self.controller:reqData(self.actId)
  return true
end




function FestivalActFireworksNode:refreshUI()
      if self.selectNode then
        self.selectNode:setVisible(self.controller.itemNum > 0 )
         self.selectNode:refreshData({maxNum = self.controller.itemNum})
         self.ui.m_btn1:setEnabled(self.controller.itemNum > 0 and self.selectNode:getCurNum() > 0) 
      end
      self.ui.m_lbItemNum:setVisible(self.controller.itemNum == 0)
      self.ui.m_lbItemNum:setString(table.concat({getLang("102133"),getLang("671004"),":",self.controller.itemNum}))
      --刷新排行榜
      
      self.ui.m_nodeRank:setVisible(self.controller.rankFirst ~=nil)
      
      if self.controller.rankFirst then
        local name = self.controller.rankFirst.name
        if self.controller.rankFirst.allianceName and self.controller.rankFirst.allianceName ~= "" then
            name = table.concat({"[",self.controller.rankFirst.allianceName,"]",name})
        end
        self.ui.m_lbName:setString(name)
       -- self.ui.m_lbRank:setString("1")
       -- self.ui.m_lbRank:enableShadow(cc.c3b(0,0,0), cc.size(0,-2), 2)
      
      end
       ---刷新buffer
      for i,v in ipairs(self.controller.buffer) do
          self.ui["m_nodePic"..i]:removeAllChildren()
          local itemData = {pic = v.pic,name = v.name,desc = v.desc}
          LibaoCommonFunc.createItemInfoShow(itemData, self.ui["m_nodePic"..i], 88, nil, nil, nil, true)
          
          self.ui["m_lbLV"..i]:setString("LV."..v.level)
            
            if v.endTime > getTimeStamp() then
                if self["entry"..i] then
                  self:getScheduler():unscheduleScriptEntry(self["entry"..i])
                   self["entry"..i] = nil
                end   
              self["entry"..i] = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
               self:onUpdateTime(i,v.endTime)
                   end, 1, false))
               self:onUpdateTime(i,v.endTime)
            else
               self.ui["m_lbtime"..i]:setString("00:00:00")
            end
      end

      --免费领奖倒计时
      self.ui.m_nodeEffect:setVisible(self.controller.freeCdTime <= getTimeStamp())
      self.ui.m_btnItemFree:setEnabled(self.controller.freeCdTime <= getTimeStamp())
      if self.effectNode  then
        self.effectNode:setVisible(self.controller.freeCdTime <= getTimeStamp())
      end
      if self.controller.freeCdTime > getTimeStamp() then
         if self.entry5 then
          self:getScheduler():unscheduleScriptEntry(self.entry5)
          self.entry5 = nil
         end
         self.entry5 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
                self:onUpdateTime(5,self.controller.freeCdTime)
                 end, 1, false))
          self:onUpdateTime(5,self.controller.freeCdTime)
      else
          self.ui.m_lbtime5:setString( getLang("114213"))
        
      end

end

function FestivalActFireworksNode:onUpdateTime(i,endTime)
 
    local leftTime = endTime- getTimeStamp()
    if leftTime > 0 then
      self.ui["m_lbtime"..i]:setString(CC_SECTOA(leftTime))
    else
      self:getScheduler():unscheduleScriptEntry(self["entry"..i])
      self["entry"..i] = nil
      self.ui["m_lbtime"..i]:setString(i == 5 and getLang("114213") or "00:00:00")
      if i == 5  then
         self.ui.m_nodeEffect:setVisible(true)
         self.ui.m_btnItemFree:setEnabled(true)
      end
    end
end


function FestivalActFireworksNode:onClickFireBtn( ... )
  -- body
    self.ui.m_btn1:setEnabled(false)
    if self.selectNode then
       self.controller:reqFire(self.actId,self.selectNode:getCurNum())
    end
end


function FestivalActFireworksNode:onClickFreeBtn( ... )
  -- body
   self.ui.m_btnItemFree:setEnabled(false)
   self.controller:reqFreeReward(self.actId)

end

--奖池预览
function FestivalActFireworksNode:onClickRewardPool()
  --self.rewardPool = {"","","43001180"}
    if not self:isVisible() then
         return
	  end
    local rewardId = self.rewardPool[3]
    if rewardId ~= "" then
      local rwd = GlobalData:call("getCachedRewardData", rewardId)

      local rwdData = arrayToLuaTable(rwd)
      
      if rwdData and #rwdData > 0 then
        local tblData = {}
        local tmpRow = {}
        for index, item in ipairs(rwdData) do
          table.insert(tmpRow, { goods_id = item.value.id, num = item.value.num })

          if #tmpRow == 4 then 
                  table.insert(tblData, tmpRow)
                  tmpRow = {}          
              end
        end
        if #tmpRow > 0 then 
            table.insert(tblData, tmpRow)
          end
        local view = Drequire("game.activity.DiamonDiscount.DiamondDiscountRewardView"):create(tblData,self.rewardPool[1], self.rewardPool[2])
        PopupViewController:addPopupView(view)
      else
         GlobalData:call("requestRewardData", rewardId)
      end
    end
  
end


function FestivalActFireworksNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "FestivalActFireworks_refresh") 
    registerScriptObserver(self,self.onClickRewardPool,"MSG_GET_REWARD_DETAIL_BACK")  
end

function FestivalActFireworksNode:onExit( )
   unregisterScriptObserver(self, "FestivalActFireworks_refresh")
   unregisterScriptObserver(self,"MSG_GET_REWARD_DETAIL_BACK")
   for i = 1,5 do
     if self["entry"..i] then
       self:getScheduler():unscheduleScriptEntry(self["entry"..i])
       self["entry"..i] = nil
      end  
   end
    
    
end

function FestivalActFireworksNode:onClickDetailBtn(...)
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.helpDialog))
    PopupViewController:addPopupView(view)
end

function FestivalActFireworksNode:onClickRankBtn(...)
  local view = Drequire('game.FestivalActivities.SixAnniversary.FestivalActFireworkRankView'):create(self.actId)
  PopupViewController:addPopupView(view)
end

return FestivalActFireworksNode