local Utils = Drequire('game.formationTrain.utils.Utils')
local iconCellWidth = 84
local AbyssWarBattleSuccess = class("AbyssWarBattleSuccess", function( )
	return PopupBaseView:create()
end)

local ButtonSmoker = Drequire("Editor.ButtonSmoker")

function AbyssWarBattleSuccess:create(parmas)

	
    local view = AbyssWarBattleSuccess.new()
    Drequire("game.AbyssWar.AbyssWarBattleSuccess_ui"):create(view, 5)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarBattleSuccess:ctor()
  
 
end


--miniMap
function AbyssWarBattleSuccess:initView(parmas)
    
	 
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
    
    self.m_rewardData = {}
    
    for k,v in pairs(parmas.rewardArray) do
        local data = {}
        data.type = v.type
        data.value = v.value
        if  data.value.rewardAdd  and data.rewardAdd ~= "" then
            data.value.count = data.value.rewardAdd
        end

        if v.value.itemId ~= "36013921" then
            self.m_rewardData[#self.m_rewardData+1] = data
        else 
            gold = data
        end
    end
    
     if next(gold) ~= nil then
        table.insert(self.m_rewardData, 1, gold)
    end
    
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	local spine = self:createAnimation("sk_trade_result.atlas", "sk_trade_result.json")
    if spine then
		self.ui.m_nodeSpine1:addChild(spine)
		spine:setAnimation(0, "ani1_victory", true)
    end
    
	self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})
    self.m_gridView:reloadData()
    
    local currIndex = AbyssWarController:getInstance().currAreaInfo.index
    self.ui.m_pLabelLevel:setString(AbyssWarController:getInstance():getPointName(tonumber(currIndex) ))
    
      self.continueTime = 4

    self.ui.m_pLabelTips:setString(getLang("52793126"))--52793128=您的军队在战斗中被击败了
    self.ui.m_pMarqueeTime:setString(getLang("52793123"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnContinue, getLang("52793122"))

    self.ui.m_pSpriteAuto:setVisible(AbyssWarController:getInstance().isAutoFig)

    local width = 48 +  self.ui.m_pMarqueeTime:getContentSize().width/2 + 10
    self.ui.m_pNodeAuto:setPositionX(-width/2)
    return true
end


function AbyssWarBattleSuccess:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function AbyssWarBattleSuccess:onTouchBegan( x, y )
	-- if isTouchInside(self.ui.m_nodeContent, x, y) then
	-- 	return false
	-- end
	return true
end

function AbyssWarBattleSuccess:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end



function AbyssWarBattleSuccess:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_rewardData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_rewardData[dataIdx])
    else
        self:refreshItemNode(cell, self.m_rewardData[dataIdx])
	end
	return cell
end


function AbyssWarBattleSuccess:createItemNode(reward)
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth, true)
    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width, 0))
    -- bg:setFlipX(true)
    baseNode:addChild(bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-5, 2))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
    --baseNode:setScale(0.84)
    return baseNode
end

function AbyssWarBattleSuccess:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
end

function AbyssWarBattleSuccess:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData / 5)
end

function AbyssWarBattleSuccess:numberOfGridsInCell(tab)
	return 5
end


function AbyssWarBattleSuccess:gridSizeForTable(tab, idx)
	return iconCellWidth + 5, iconCellWidth + 5
end

function AbyssWarBattleSuccess:onCloseBtnClick(  )
	self:call("closeSelf")
    PopupViewController:call('removeLastPopupView')
    gNotifierCenter:trigger("AbyssWar_CallBackUpdate",tbl)
end

function AbyssWarBattleSuccess:onEnter()
   
     if AbyssWarController:getInstance().isAutoFig then
        self:openCountdown()
     end 
end 

function AbyssWarBattleSuccess:onExit()
     self:closeCountdown()
end 

function AbyssWarBattleSuccess:onAuto()
    AbyssWarController:getInstance().isAutoFig = not AbyssWarController:getInstance().isAutoFig
    self.ui.m_pSpriteAuto:setVisible(AbyssWarController:getInstance().isAutoFig)
    
    
    if AbyssWarController:getInstance().isAutoFig then
        self:openCountdown()
    else 
         self:closeCountdown()
          CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnContinue, getLang("52793122"))
    end
  
    
end 

function AbyssWarBattleSuccess:openCountdown()

   
    self:closeCountdown()
  
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
    self:updateTime(dt)
           end, 1, false))
end 

function AbyssWarBattleSuccess:closeCountdown()
     if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
   
end 
---活动倒计时
function AbyssWarBattleSuccess:updateTime(dt)
   self.continueTime = self.continueTime - 1
   
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnContinue, getLang("52793122").."("..self.continueTime..")")
   if self.continueTime <= 0 then
    --   ButtonSmoker:setText(self.m_btnContinue, "52793133")
      CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnContinue, getLang("52793122"))
      self:closeCountdown()
      self:onClickContinue()
   end
end 

function AbyssWarBattleSuccess:onClickReturn(  )
    self:call("closeSelf")
    PopupViewController:call('removeLastPopupView')
    gNotifierCenter:trigger("AbyssWar_CallBackUpdate")
end

function AbyssWarBattleSuccess:onClickContinue(  )
    self:call('closeSelf')
    PopupViewController:call('removeLastPopupView')
    AbyssWarController:getInstance():updateFightData()
    AbyssWarController:getInstance():requestFight()
end

return AbyssWarBattleSuccess