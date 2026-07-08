local Utils = Drequire('game.formationTrain.utils.Utils')
local iconCellWidth = 120
local col = 4
local AllianceBoxRewardResult = class("AllianceBoxRewardResult", function( )
	return PopupBaseView:create()
end)

function AllianceBoxRewardResult:create(parmas)

	
    local view = AllianceBoxRewardResult.new()
    Drequire("game.alliance.AllianceBoxRewardResult_ui"):create(view, 5)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
end

function AllianceBoxRewardResult:ctor()
    CCLoadSprite:call("loadDynamicResourceByName", "AllianceBoxReward_face")
end

function AllianceBoxRewardResult:onEnter()
     
end 

function AllianceBoxRewardResult:onExit()
    
end 

function AllianceBoxRewardResult:onTouchBegan( x, y )
    self.touchPoint = ccp(x, y)
	return true
end

function AllianceBoxRewardResult:onTouchEnded( x, y )
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then 
        return 
    end

	if isTouchInside(self.ui.m_nodeTouch, x, y) then
		return
	end
	self:onCloseBtnClick()
end

function AllianceBoxRewardResult:initView(parmas)
    self:call("setModelLayerOpacity", 0)
	--touch
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end
	self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

	self.ui.m_lblRwdTitle:setString(getLang("102139"))
    self.ui.m_lblClickTips:setString(getLang("53142828"))
    
    self.m_arrReward = {}
    if parmas then
        self.m_arrReward = parmas
    end
    
	--动画
    local spine1 = self:createAnimation("sk_AllianceBoxReward_ani1.atlas", "AllianceBoxReward_ani1.json")
    if spine1 then
		self.ui.m_nodeAni1:addChild(spine1)
		spine1:setAnimation(0, "animation", true)
    end

	local spine2 = self:createAnimation("sk_AllianceBoxReward_ani2.atlas", "AllianceBoxReward_ani2.json")
    if spine2 then
		self.ui.m_nodeAni2:addChild(spine2)
		spine2:setAnimation(0, "animation", true)
        self.ui.m_sprHeadBg:setVisible(false)
    else
        self.ui.m_sprHeadBg:setVisible(true)
    end

    --根据奖品数量设置tableView及父节点长度，达到使奖励居中目的
    local colNum = col
    if #self.m_arrReward > 0 and #self.m_arrReward < col then
        colNum = #self.m_arrReward
    end
    self.ui.m_nodeList:setContentSize(cc.size((iconCellWidth+5)*colNum, self.ui.m_nodeList:getContentSize().height))

	--奖励列表
	self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeList, owner = self})
    self.m_gridView:reloadData()
    
    return true
end

function AllianceBoxRewardResult:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_arrReward then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = self:createItemNode(self.m_arrReward[dataIdx])
    else
        self:refreshItemNode(cell, self.m_arrReward[dataIdx])
	end
	return cell
end

function AllianceBoxRewardResult:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_arrReward / col)
end

function AllianceBoxRewardResult:numberOfGridsInCell(tab)
	return col
end

function AllianceBoxRewardResult:gridSizeForTable(tab, idx)
	return iconCellWidth + 5, iconCellWidth + 5
end

function AllianceBoxRewardResult:createAnimation(atlasName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. atlasName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

function AllianceBoxRewardResult:createItemNode(reward)
    local baseNode = cc.Node:create()
    local nodeSize = cc.size(iconCellWidth, iconCellWidth)
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    itemkuang:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    baseNode:addChild(itemkuang)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, iconCellWidth-10, true)

    -- 物品node
    local iconNode = cc.Node:create()
    iconNode:setPosition(cc.p(nodeSize.width/2, nodeSize.height/2))
    iconNode:setTag(2)
    baseNode:addChild(iconNode)

    --背景
    local bg = CCLoadSprite:call("createScale9Sprite", "frame_03.png")
    bg:setAnchorPoint(cc.p(0, 0))
    bg:setContentSize(cc.size(176, 22))
    local scale = iconCellWidth / bg:getContentSize().width
    bg:setScaleX(-scale)
    bg:setPosition(cc.p(nodeSize.width -12, 12))
    baseNode:addChild(bg)

    --数量
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(254, 255, 217))
    numLabel:setPosition(cc.p(nodeSize.width-15, 12))
    numLabel:setAnchorPoint(cc.p(1, 0))
    numLabel:setTag(4)
    baseNode:addChild(numLabel)

    if reward.value.rewardAdd and reward.rewardAdd ~= "" then
        reward.value.count = reward.value.rewardAdd
    end
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth*0.80, nil, numLabel, nil, true)
    
    return baseNode
end

function AllianceBoxRewardResult:refreshItemNode(node, reward)
    local iconNode = node:getChildByTag(2)
    local numLabel = node:getChildByTag(4)
    LibaoCommonFunc.createRewardItemInfo(reward, iconNode, iconCellWidth*0.80, nil, numLabel, nil, true)
end

function AllianceBoxRewardResult:onCloseBtnClick()
	self:call("closeSelf")
end

return AllianceBoxRewardResult