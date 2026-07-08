local FestivalActivitiesBattlePassBoxPreView = class("FestivalActivitiesBattlePassBoxPreView", function()
 return PopupBaseView:create() 
end)

local default_ccb_ui = "game.activity.BattlePassNew.FestivalActivitiesBattlePassBoxPreView_ui"

function FestivalActivitiesBattlePassBoxPreView:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller =  require("game.activity.BattlePassNew.FestivalActivitiesBattlePassControllerNew").getInstance()
end

function FestivalActivitiesBattlePassBoxPreView:create(actId, ccb_ui)
	self.actId = actId
	CCLoadSprite:call("loadDynamicResourceByName", "57394_face")
	CCLoadSprite:call("doResourceByCommonIndex",3, true)
	local node = FestivalActivitiesBattlePassBoxPreView.new(actId, ccb_ui)
	registerTouchHandler(node)
	node:setTouchEnabled(true)
	if node:initNode() then return node end
end

function FestivalActivitiesBattlePassBoxPreView:initNode( )	
    self.ui.m_TitleL:setString(getLang("138572"))
    self.ui.m_TitleNormal:setString(getLang("660045"))
    self.ui.m_TitleBetter:setString(getLang("660044"))
    self.ui.m_TitleBest:setString(getLang("660043"))
    self:setReward(self.controller.commonRewardId, true, self.ui.m_nodeNormalReward)
    self:setReward(self.controller.grandPrizeId, true, self.ui.m_nodeBestReward)
    self:setReward(self.controller.seniorRewardId, true, self.ui.m_nodeBetterReward)
	return true
end

function FestivalActivitiesBattlePassBoxPreView:setReward( rewardId, requestFromServer, node )
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
    local rewardData = arrayToLuaTable(reward)
	Dprint("clytestId",rewardId,reward,#rewardData)

    if #rewardData > 0 then
        local rewardTbl = {}
        for i = 1, #rewardData do
          local data = rewardData[i]          
          local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","goods",data.value.id,"color")) or 0
          local isBling = quality > 4 and true or false
          local goodId = data.value.id
          local type = 0
          if CCCommonUtilsForLua:isEquip(goodId) then
            type = 1
          elseif CCCommonUtilsForLua:isDragonSkill(goodId) then
            type = 2
          end
          rewardTbl[i] =  {itemId = goodId, itemNum = data.value.num, type= type, isBling = isBling, blingScale = 0.65}
        end
        self:createScrollView(node, rewardTbl, 60, 60)
        --self.ui:setTableViewDataSource("m_listView", rewardData)
    elseif requestFromServer then
        GlobalData:call("requestRewardData", rewardId)
    end
end

function FestivalActivitiesBattlePassBoxPreView:onEnter(  )
    local function onGetRewardDetailBack(ref)
        local rewardId = ""
        if ref then rewardId = ref:getCString() end
        if self.controller.commonRewardId and self.controller.commonRewardId == rewardId then
          Dprint("clytestcommonRewardId")
          self:setReward(self.controller.commonRewardId, false, self.ui.m_nodeNormalReward)
        elseif self.controller.grandPrizeId and self.controller.grandPrizeId == rewardId then
          Dprint("clytestgrandPrizeId")
          self:setReward(self.controller.grandPrizeId, false, self.ui.m_nodeBestReward)
        elseif self.controller.seniorRewardId and self.controller.seniorRewardId == rewardId then
          Dprint("clytestseniorRewardId")
          self:setReward(self.controller.seniorRewardId, false, self.ui.m_nodeBetterReward)
        end
    end
    local handler = self:registerHandler(onGetRewardDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesBattlePassBoxPreView:onExit(  )
  CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function FestivalActivitiesBattlePassBoxPreView:onTouchBegan(x, y)
    if touchInside(self.ui.m_buildBG, x, y) then
        return false
    end
    return true
end

function FestivalActivitiesBattlePassBoxPreView:createScrollView(parentNode, rewardTbl, width, height)
  local scrollView = cc.ScrollView:create()
  local viewtSize = cc.size(parentNode:getContentSize().width, parentNode:getContentSize().height)
  local itemsize = cc.size(width, height)
  scrollView:setViewSize(viewtSize)
  scrollView:setPosition(CCPoint(0,0))
  scrollView:setScale(1.0)
  scrollView:ignoreAnchorPointForPosition(true)
  scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
  scrollView:setClippingToBounds(true)
  scrollView:setBounceable(true)
  scrollView:setTouchEnabled(#rewardTbl > 8)
  parentNode:addChild(scrollView)
  local layer = cc.Layer:create()
  layer:setAnchorPoint(cc.p(0,0))
  layer:setContentSize(cc.size(width * #rewardTbl,viewtSize.height))

  for i=1,#rewardTbl do
      local itemData = rewardTbl[i]
      local node = cc.Node:create()
      node:setContentSize(itemsize)
      local itemNode = cc.Node:create()
      node:addChild(itemNode)  
      itemNode:setPosition(cc.p(itemsize.width/2,itemsize.height/2))    
      LibaoCommonFunc.createItemInfoShow(itemData, itemNode, 50, nil, nil, nil, true)

      local itemNumBg = CCLoadSprite:call("createSprite", "BG_yingxiongdengji.png")
      itemNumBg:setAnchorPoint(0, 0)
      itemNumBg:setScaleY(0.8)
      itemNumBg:setPositionX(5)
      node:addChild(itemNumBg)

      local itemNumLabel = cc.Label:createWithSystemFont("", "Helvetica", 12, cc.size(0.0,0))
      node:addChild(itemNumLabel)
      itemNumLabel:setAnchorPoint(1, 0.5)
      itemNumLabel:setPosition(cc.p(48,10))  
      itemNumLabel:setString(CC_CMDITOA(itemData.itemNum)) 

      layer:addChild(node)
      node:setPosition(width * (i-1), 10) 
  end
  local wid = #rewardTbl*width
  scrollView:setContentSize(cc.size(wid,viewtSize.height))
  scrollView:addChild(layer)
end

function FestivalActivitiesBattlePassBoxPreView:onTouchMoved(x, y)

end
function FestivalActivitiesBattlePassBoxPreView:onTouchEnded(x, y)
	PopupViewController:call("removePopupView", self)
end
function FestivalActivitiesBattlePassBoxPreView:onClickClose()
	PopupViewController:call("removePopupView", self)
end
return FestivalActivitiesBattlePassBoxPreView