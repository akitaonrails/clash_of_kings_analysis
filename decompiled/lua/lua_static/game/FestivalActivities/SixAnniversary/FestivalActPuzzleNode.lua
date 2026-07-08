---拼图界面
local FestivalActPuzzleNode = class("FestivalActPuzzleNode", cc.Layer)

local  FestivalActPuzzleItem = class(" FestivalActPuzzleItem",cc.Node)


function FestivalActPuzzleNode:ctor(actId, ccb_ui)
    local dynamicRes = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  actId, "dynamicRes")
    local res = dynamicRes ~= "" and dynamicRes or "Puzzle_face"
    CCLoadSprite:call("loadDynamicResourceByName",res)
	ccb_ui = ccb_ui or "game.FestivalActivities.SixAnniversary.FestivalActPuzzleNode_ui"
	Drequire(ccb_ui):create(self, 0)
	self.controller = require("game.FestivalActivities.SixAnniversary.FestivalActPuzzleCtr").getInstance()
	self.actId = actId
   self.piece = {}
end

function FestivalActPuzzleNode:create(actId, ccb_ui)
	local node = FestivalActPuzzleNode.new(actId, ccb_ui)
	if node:initNode() then return node end

end

function FestivalActPuzzleNode:initNode( )
	registerTouchHandler(self)
  self:setTouchEnabled(true)
	self:setSwallowsTouches(true)

	self.puzzleColumn = 4

    self.curTag = 1
    self.piece = {}
    self.controller:reqData(self.actId)
    self.finishLocalStr =  "isPlayPuzzleFinished".. PlayerInfoController:getUid() 
	return true
end

function FestivalActPuzzleNode:refreshUI()
  for i = 1, 2 do
      self.ui["m_btn"..i]:setEnabled(self.curTag ~= i)
  end
	local layerSize = self.ui.m_layerPuzzle:getContentSize()


   ---碎片 摆放

   -- dump(self.controller.itemIds,"self.controller.itemIds----")
    --dump(self.controller.items," self.items----")
    for i,v in ipairs(self.controller.itemIds) do
    	local info = self.controller.items[v]
    	if not self.piece[i] then
    		
    	   self.piece[i] = FestivalActPuzzleItem:create(info)
           self.ui.m_layerPuzzle:addChild(self.piece[i])
           local size =  self.piece[i]:getContentSize()
           local lastXItem = self.piece[i -1]
           local lastYItem = self.piece[i - self.puzzleColumn]
           local isNewline = i%self.puzzleColumn== 1 and 0 or 1

           local x = lastXItem and isNewline * (lastXItem:getPositionX() + lastXItem:getContentSize().width ) or 0
           local y = lastYItem and lastYItem:getPositionY() - size.height  or layerSize.height - size.height
           
           self.piece[i]:setPosition(cc.p(x,y)) 
        else
        	self.piece[i]:refreshItem(info)

    	end
    end
   --进度
    local scoreData = self.controller.scoreData[self.curTag]
    if scoreData then
       
        local progressBarSize = self.ui.m_nodePro:getContentSize()
        local viewWidth = progressBarSize.width - 60
       
         local progressView =
            createACommonProgressView(
            scoreData.award,
            scoreData.pro,
            function(one)
               self.controller:reqReward(self.actId, scoreData.type,one.target,one.index)
            end,
            viewWidth
        )
        if  progressView then
            self.ui.m_nodePro:removeAllChildren()
            progressView:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
            self.ui.m_nodePro:addChild(progressView)
            progressView:scrollToFirstCanRewardNode()
        end
    end
   
   
    local isPlayPuzzleFinished = cc.UserDefault:getInstance():getBoolForKey(self.finishLocalStr, false)
    if self.controller:isPuzzleFinished() then
       
       
         if isPlayPuzzleFinished == false then
            local data = {title = "670939",pic = "pintu_lit.png" ,btnName = "101274"}
            local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data)
             PopupViewController:call("addPopupView", view)
             cc.UserDefault:getInstance():setBoolForKey(self.finishLocalStr, true) 
         end
    else
        if isPlayPuzzleFinished then
            cc.UserDefault:getInstance():setBoolForKey(self.finishLocalStr, false) 
        end
    end

    ---分享领奖
    --self.controller.shareReward = "36005123;1"
    if  self.controller.shareReward ~= "" then
        local getShareData = {}
        
        for i,v in ipairs(string.split( self.controller.shareReward,"|")) do
            local item = string.split(v,";")
    		    getShareData[item[1]] = item[2]
    	end
        self.controller:popGetItemView(getShareData)
        self.controller.shareReward = ""
    end
   ---描述
    local dialogID= {"670943","670945"}
    self.ui.m_lbDesc:setString(getLang(dialogID[self.curTag]))

end


function  FestivalActPuzzleNode:onTouchEnded( x,y )
end

function  FestivalActPuzzleNode:onTouchBegan(x,y)
     if  touchInside(self.ui.m_layerPuzzle, x, y)  and self.ui.m_layerPuzzle:isVisible(true) then
     
     	for i=1,#self.controller.itemIds do
     		local itemID = self.controller.itemIds[i]
             if self.piece[i] and touchInside( self.piece[i],x,y) and  self.controller.items[itemID]  then
                if self.controller.items[itemID].num > 0 then
                    local pic =  self.controller.items[itemID].pic
                    local desc =  CCCommonUtilsForLua:call("getPropById", itemID, "description")
                    local name =  CCCommonUtilsForLua:call("getPropById", itemID, "name")
                    local isbtnEnabled = self.controller.items[itemID].num > 1
                    local data = {isBtnEnabled = isbtnEnabled,num = 1,numBg = "title_bg.png",title = name,pic = pic ,desc = desc,btnName = "101000",btnCallBack = function ( ... )
                     -- body
                         YesNoDialog:show(getLang("670937"), function ( ... )
                       -- body
                   
                             self.controller:reqShare(self.actId,itemID)
                       end) 
                      
                    end}
                    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActPuzzleTip.ccbi")
                    PopupViewController:call("addPopupView", view)
                elseif self.curTag ~= 2 then
                    self:onClickBtn2()
                end
			    break
			   end
     		
     	end
     	
		return true
	 end
end

function FestivalActPuzzleNode:onClickBtn1(  )

    if self.curTag == 1 then return  end
    self.curTag = 1
    self:refreshUI()

end

function  FestivalActPuzzleNode:onClickBtn2()
  if self.curTag == 2 then return  end
     self.curTag = 2
     self:refreshUI()
end


function FestivalActPuzzleNode:playFlyAnimation( ref )
	-- body
	local data = dictToLuaTable(ref)
 
	if not data then return end
	  local toPosIndex = self.controller.items[data.itemId] and self.controller.items[data.itemId].index or 0
    
      if toPosIndex > 0 then
     	local picName = self.controller.items[data.itemId].pic
      local pic = CCLoadSprite:call("createSprite",picName)
      self.ui.m_nodeAni:addChild(pic)
     
      local toPos = self.ui.m_nodeAni:convertToNodeSpace(self.piece[toPosIndex]:convertToWorldSpace(cc.p(0,0)))
      local pieceSize = self.piece[toPosIndex]:getSize()
     	local moveto = cc.MoveTo:create(0.3, cc.p(toPos.x + pieceSize.width/2,toPos.y + pieceSize.height/2))
     	local callFunc = cc.CallFunc:create(function ( ... )
     		-- body
     		 pic:removeFromParent()
     	end)
     	pic:runAction(cc.Sequence:create(moveto,callFunc))
     end
     
end
function FestivalActPuzzleNode:onEnter( )
    registerScriptObserver(self, self.refreshUI, "FestivalActPuzzle_refresh") 
    registerScriptObserver(self, self.playFlyAnimation, "FestivalActPuzzle_palyAni")
end

function FestivalActPuzzleNode:onExit( )
	 unregisterScriptObserver(self, "FestivalActPuzzle_refresh")
     unregisterScriptObserver(self, "FestivalActPuzzle_palyAni")
end



------碎片


function FestivalActPuzzleItem:create(data)
    local view = FestivalActPuzzleItem.new(data)
 
    if view:initView(data) then
        return view
    end
end
function FestivalActPuzzleItem:initView(data)
 
   local picName = data.pic
   if data.num == 0 then
      picName = "unknow.png"
   end
    local pic = CCLoadSprite:call("createSprite",picName)
    pic:setAnchorPoint(0.5, 0.5)
    local size = pic:getContentSize()
    self:setContentSize(size)
    self:addChild(pic)
    pic:setPosition(cc.p(size.width/2,size.height/2))

    local labelBg = CCLoadSprite:call("createSprite","title_bg.png")
     labelBg:setAnchorPoint(1, 0)
     self:addChild(labelBg)
     labelBg:setPosition(cc.p(size.width-2,1))
     labelBg:setVisible(data.num > 0)
     self.itemNumLabel = cc.Label:createWithSystemFont("x"..data.num, "Helvetica", 18, cc.size(0,0))
     self.itemNumLabel:setAnchorPoint(1, 0.5)
    --itemNumLabel:setColor(cc.c3b(108,108,108))
     labelBg:addChild( self.itemNumLabel)
     local bgSize = labelBg:getContentSize()
     self.itemNumLabel:setPosition(cc.p(bgSize.width*0.95,bgSize.height/2))
      
     self.pic = pic
     self.lastnum = data.num
     self.labelBg = labelBg
    return true
end
function FestivalActPuzzleItem:getSize()
	-- body
	return self:getContentSize()
end


function FestivalActPuzzleItem:refreshItem( data )
	-- body
    self.itemNumLabel:setString("x"..data.num)
    if data.num > 0 and self.lastnum == 0 then
        --这里主要是为了避免刷新就换图
        self.lastnum = data.num
       local sf = CCLoadSprite:call("getSF", data.pic)
       if sf then
          self.pic:setSpriteFrame(sf)
       end
       self.labelBg:setVisible(true)
    end
   
end


return FestivalActPuzzleNode