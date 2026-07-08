---珍宝森林 色子
local FestivalActivitiesDiceView =
    class(
    "FestivalActivitiesDiceView",
    function()
        return PopupBaseView:create()
    end
)

function FestivalActivitiesDiceView:create(actId)
  CCLoadSprite:call("loadDynamicResourceByName", "treasureForest_face")
    local view = FestivalActivitiesDiceView.new()
    Drequire("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceView_ui"):create(view, 1)
    if view:initView(actId) then
        return view
    end
end

function FestivalActivitiesDiceView:initView(actId)
     self.controller = require("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceControllerNew").getInstance()
    self.chessType = 0
   
    self.actId = actId
   
  

    local  scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_chessScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	scrollView:setViewSize(viewSize)
	scrollView:setPosition(CCPoint(0,0))
	scrollView:setScale(1.0)
	scrollView:ignoreAnchorPointForPosition(true)
	scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scrollView:setClippingToBounds(true)
    scrollView:setBounceable(false)
     scrollView:setTouchEnabled(true)
    self.scrollView = scrollView
    self.ui.m_chessScroll:addChild(scrollView)
    self.chessLayer = nil
  
   self:refreshUI()

    local realSize = cc.Director:getInstance():getIFWinSize()
    local scl9H = cc.Director:getInstance():getIFWinSize().height - 1136
     self.ui.m_nodeDiBg:setVisible(scl9H > 0)
    if scl9H  > 0 then
         self.ui.m_nodeDiBg:setPreferredSize(cc.size(640, scl9H))
    end
   
   return true
end
function FestivalActivitiesDiceView:paySuccess(ref)
    local id = ref and ref:getCString()
    if not id then return end
    local para5= CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para5")
	--para5 = "765547,765548,765549"
	local payIds = string.split(para5,",")
	for i = 1, #payIds do
		if id == payIds[i] then
            local itemCnt = getToolCount(self.itemId)
            self.ui.m_lbItemNum:setString(itemCnt)
            self.ui.m_throwBtn:setEnabled(itemCnt > 0 )
            self.controller:postRedMsg(self.actId)
			break
		end
	end
end
function FestivalActivitiesDiceView:onEnter()

   registerScriptObserver(self, self.playDiceAnimation, "FestivalActivitiesDice_playAnimation")
   registerScriptObserver(self, self.refreshUI, "MSG_FESTIVAL_ACTIVITIES_DATA")
   registerScriptObserver(self, self.paySuccess, PAYMENT_COMMAND_RETURN)
   
end

function FestivalActivitiesDiceView:onExit()

   unregisterScriptObserver(self, "FestivalActivitiesDice_playAnimation")
   unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
   unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function FestivalActivitiesDiceView:refreshUI(ref)
    if ref then
        local tbl = dictToLuaTable(ref)
        if tbl.activityId ~= self.actId then return end
    end
    
    local data = self.controller:getData(self.actId)
    if not data then return end
    self.itemId = data.itemId
    local itemCnt = getToolCount(data.itemId)
    self.ui.m_lbItemNum:setString(itemCnt)
   
    self.ui.m_throwBtn:setEnabled(itemCnt > 0 )
   
    --创建更新棋盘
  
    if self.chessType ~= data.chessType then
        self.chessType = data.chessType
        if self.chessLayer then
            self.chessLayer:removeFromParent()
            self.chessLayer = nil
        end
        
        local chessdata = {chessData = data.chessReward[data.chessType],actId = self.actId,chessType = data.chessType,chessPos = data.curIndex ,floor = data.floor }
      
        self.chessLayer = Drequire("game.FestivalActivities.TreasureForest.FestivalActivitiesDiceChessLayer"):create(chessdata)
        local size = self.chessLayer:getContentSize()
       
        self.scrollView:addChild( self.chessLayer)
        self.scrollView:setContentSize(size)
        self.scrollView:setContentOffset(cc.p(0, self.scrollView:getViewSize().height - size.height))
        
        self.ui.m_nodeUseItem:removeAllChildren()
        local item = {itemId = data.itemId,type = 0 }
        LibaoCommonFunc.createItemInfoShow(item, self.ui.m_nodeUseItem, 60, nil, nil, nil, true) 
        self.ui.m_nodeUseItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
        
    else
          self.chessLayer:refreshUI({chessdata = data.chessReward[self.chessType],floor = data.floor})
    end
    local rewards  = {}
    if data.diceRewards and next(data.diceRewards) ~= nil then
       for i = 1, #data.diceRewards do
            table.insert(rewards,data.diceRewards[i])
        end
        data.diceRewards = {}
    end

    if data.radomRewards and  next(data.radomRewards) ~= nil then
       for i = 1, #data.radomRewards do
            table.insert(rewards,data.radomRewards[i])
        end
        data.radomRewards = {}
    end
    if #rewards > 0 then
        createTableFlyReward(rewards, false)
       
    end

end
function FestivalActivitiesDiceView:createAnimation( fileName,jsonName,name)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local json = rootPath .. jsonName
    local atlas = rootPath .. fileName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then
            animationObj:setAnimation(0, name, true)           
            return animationObj
        end
    end
    return nil
end
function FestivalActivitiesDiceView:playDiceAnimation()
      -- 骰子动画
    if not  self.m_diceObj then
         self.m_diceObj= self:createAnimation("sk_kingdomWar_dice.atlas", "dice.json","kaishi")
         if self.m_diceObj then
              self.ui.m_diceNode:addChild(self.m_diceObj)
               local data = self.controller:getData(self.actId) 
               local function animationCallBack( event )
                
                 if event.animation == "kaishi" then
                     self.m_diceObj:setAnimation(0, "Loop", true)
                 elseif event.animation == "Loop" then
                   
                    self.m_diceObj:setToSetupPose()
                    self.m_diceObj:setAnimation(0, "shaizi0"..data.step, false)
                 else
                      -- 通知棋子跳动
                    self.m_diceObj:setVisible(false)
                    local dict = CCDictionary:create()
                    dict:setObject(CCInteger:create(data.step), "jumpNum")
                    CCSafeNotificationCenter:postNotification("MSG_CHESS_JUMP", dict)
                    
                 end   
             end 
             self.m_diceObj:registerSpineEventHandler(animationCallBack, spEventType.SP_ANIMATION_COMPLETE)
         end
    end
    if self.m_diceObj then
       self.m_diceObj:setVisible(true)
       self.m_diceObj:setAnimation(0, "kaishi", true)
    end
end


function FestivalActivitiesDiceView:onClickClose()
   PopupViewController:call("removePopupView", self)
end


function FestivalActivitiesDiceView:onClickthrow()
   
    self.ui.m_throwBtn:setEnabled(false)
    self.controller:reqExplore(self.actId)
end
function FestivalActivitiesDiceView:onClickBuyBtn()
   local view = Drequire("game.CommonPopup.ItemGetMethodView"):create( self.itemId )
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

return FestivalActivitiesDiceView
