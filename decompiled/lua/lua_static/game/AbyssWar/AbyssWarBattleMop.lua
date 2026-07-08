local Utils = Drequire('game.formationTrain.utils.Utils')
local iconCellWidth = 84
local AbyssWarBattleMop = class("AbyssWarBattleMop", function( )
	return PopupBaseView:create()
end)

function AbyssWarBattleMop:create(resultData)

	
    local view = AbyssWarBattleMop.new()
    Drequire("game.AbyssWar.AbyssWarBattleMop_ui"):create(view, 0)
	if view:initView(resultData) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function AbyssWarBattleMop:ctor()
  
 
end


--miniMap
function AbyssWarBattleMop:initView(resultData)
    
	self.resultData = resultData

	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end

    self.m_rewardData = {}
    
    local gold = {}
    for k,v in pairs(self.resultData.reward) do
        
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
       
    self.ui.m_pLabelLevel:setString(AbyssWarController:getInstance():getPointName(resultData.currIndex))
    self.ui.m_pLabelLevelNum:setString(resultData.dsIndex)
    return true
end


function AbyssWarBattleMop:createAnimation(fileName, jsonName)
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

function AbyssWarBattleMop:onTouchBegan( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return false
	end
	return true
end

function AbyssWarBattleMop:onTouchEnded( x, y )
	if isTouchInside(self.ui.m_nodeContent, x, y) then
		return
	end
	self:onCloseBtnClick()
end



function AbyssWarBattleMop:gridAtIndex(tab, idx)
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

function AbyssWarBattleMop:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    LibaoCommonFunc.createItemInfoShow(reward, iconNode, iconCellWidth*0.85, nil, numLabel, nil, true)
end
function AbyssWarBattleMop:createItemNode(reward)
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

function AbyssWarBattleMop:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData / 5)
end

function AbyssWarBattleMop:numberOfGridsInCell(tab)
	return 5
end


function AbyssWarBattleMop:gridSizeForTable(tab, idx)
	return iconCellWidth + 5, iconCellWidth + 5
end

function AbyssWarBattleMop:onCloseBtnClick(  )
	self:call("closeSelf")
end

function AbyssWarBattleMop:onEnter()
end 

function AbyssWarBattleMop:onExit()
end 
function AbyssWarBattleMop:onClickReturn(  )
    self:call("closeSelf")
    PopupViewController:call('removeLastPopupView')
end

function AbyssWarBattleMop:onClickContinue(  )
    self:call('closeSelf')
    PopupViewController:call('removeLastPopupView')
    AbyssWarController:getInstance():requestFight()
end

return AbyssWarBattleMop