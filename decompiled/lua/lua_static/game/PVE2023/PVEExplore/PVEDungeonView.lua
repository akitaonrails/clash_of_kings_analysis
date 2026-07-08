--pve副本
local PVEExploreCtl = require("game.PVE2023.PVEExplore.PVEExploreCtl").getInstance()
local PVEMapBuildCtl = require("game.PVE2023.PVEBuild.PVEMapBuildCtl").getInstance()
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
local PVEDungeonView = class("PVEDungeonView", function()
    return PopupBaseView:create()
end)

local GRIDNUM = 25
local PIC_TYPE = {
    UNEXPLORE = 1, -- 未探索
    REWARD = 2, -- 奖励
    NORMARL_MONSTER_DEAD = 3, -- 普通怪死
    BOSS_MONSTER_DEAD = 4, -- boss怪死
    MONSTER_UNDEAD = 5, -- 探索出普通怪
    PLAYER_UNDEAD = 6, -- 怪没死，玩家没死
    PLAYER_DEAD = 7, -- 怪没死，玩家死
    BLANK = 8, -- 空格
    LAST_LAYER = 9, --最后一层楼梯
}
local BOX_TYPE = {
    FREE = 0, -- 空格
    REWARD = 1, -- 奖励
    MONSTER = 2, -- 普通怪
    BOSS = 3, -- boss
}
local BOX_STATUS = {
    WIN = 0, -- 玩家赢
    FAIL = 1, -- 玩家输
    DIE = 2, -- 玩家死亡
    NEXT = 3, -- 下一层
}

local CELL_HEIGHT = 97

local COLOR_TBL = {
    ["1"] = cc.c3b(18,195,38),
    ["2"] = cc.c3b(89,159,192),
    ["3"] = cc.c3b(246,232,154),
    ["4"] = cc.c3b(209,109,55),
    ["5"] = cc.c3b(213,43,43),
}

local PVEDungeonBoxCell = class("PVEDungeonBoxCell",
	function() 
		return cc.Layer:create() 
	end
)
PVEDungeonBoxCell.__index = PVEDungeonBoxCell

function PVEDungeonView:ctor(cityIndex)
    self.cityIndex = cityIndex
end

function PVEDungeonView:create(params)
    local view = PVEDungeonView.new()
    Drequire("game.PVE2023.PVEExplore.PVEDungeonView_ui"):create(view)
    if view:initNode(params) then
        return view
    end
end

function PVEDungeonView:initNode(params)
    CCLoadSprite:call("loadDynamicResourceByName", "Ramadan_face")
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)
    self.eventId = params.eventId
    self.hasAni = false
    self.isSingleTouch = false
    self.isLastLayer = false
    self.curLayer = 0
    self.m_data = {}
    for k=1, GRIDNUM do
        self.m_data[k] = {parentIns=self}
    end
    self:createTableView()
    PVEExploreCtl:reqDungeonData()
    return true
end

function PVEDungeonView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg1, x, y) 
    or touchInside(self.ui.m_bg2, x, y) then
        return true
    end

    return false
end

function PVEDungeonView:onTouchMoved(x, y)

end

function PVEDungeonView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg1, x, y) then
        self:onClickBtnBack()
    end
end

function PVEDungeonView:closeSelf()
    self:call("closeSelf")
end

function PVEDungeonView:refreshView(tbl)
    -- 每次数据更新需要刷新的
    self.isSingleTouch = false
    local isNextLayer = atoi(tbl.curLayer) > self.curLayer
    self.curLayer = atoi(tbl.curLayer)
    self.maxLayer = atoi(tbl.maxLayer)
    self.isLastLayer = self.curLayer == self.maxLayer
    if not string.isNilOrEmpty(tbl.buildId) then
        local buildConfig = PVEMapCtl:getPVEConfig():getCarrierConfig(tbl.buildId)
        self.ui.m_lbName:setString(getLang(buildConfig.name) .. " B" .. self.curLayer)
    end

    self.actionScore = atoi(tbl.actionScore)
    self.exploreTime = atoi(tbl.exploreTime)
    self.ui.m_lbSpe1:setString(getLang("52631471"))
    local str, index = PVEExploreCtl:getPveDungeonsActionLevelStr(self.eventId, self.actionScore)
    self.ui.m_lbSpe2:setString(getLang(str))
    self.ui.m_lbSpe2:setColor(index and COLOR_TBL[tostring(index)] or COLOR_TBL["1"])
    self.ui.m_lbSpe2:setPositionX(self.ui.m_lbSpe1:getPositionX()+self.ui.m_lbSpe1:getContentSize().width+5)
    self.ui.m_lbSpe3:setString(getLang("52631472", self.exploreTime))
    
    local curOpenMapArray = tbl.openMapArray or {}
    local boxStatus = BOX_STATUS.WIN
    self.m_data = {}
    for k=1, GRIDNUM do
        self.m_data[k] = {parentIns=self}
    end
    local boxStatusTbl = {}
    for k, v in ipairs (curOpenMapArray) do
        v.parentIns = self
        self.m_data[atoi(v.index)+1] = v
        if atoi(v.boxStatus) ~= BOX_STATUS.WIN then
            table.insert(boxStatusTbl, atoi(v.boxStatus))
        end
    end

    if isNextLayer then
        self.hasAni = false
        self.m_tableView:reloadData()
    end
    for k, v in ipairs(boxStatusTbl) do
        boxStatus = v
        if v == BOX_STATUS.FAIL 
        or v == BOX_STATUS.DIE then
            break
        end
    end

    self.ui.m_lbSpe5:setVisible(boxStatus ~= BOX_STATUS.WIN)
    if boxStatus == BOX_STATUS.FAIL then
        self.ui.m_lbSpe5:setString(getLang("52631506"))
        self.ui.m_nodeBlock:setVisible(true)
    elseif boxStatus == BOX_STATUS.DIE then
        self.ui.m_lbSpe5:setString(getLang("52631507"))
        self.ui.m_nodeBlock:setVisible(true)
    elseif boxStatus == BOX_STATUS.NEXT 
    and self.isLastLayer 
    and #curOpenMapArray == GRIDNUM then
        self.ui.m_lbSpe5:setString(getLang("52631508"))
        self.ui.m_lbSpe5:setColor(cc.c3b(0,255,0))
        self.ui.m_nodeBlock:setVisible(true)
        self.ui.m_sprFailed:setVisible(false)
        self.ui.m_sprSuc:setVisible(true)
    end
    
    local items = {}
    local getRewardNum = 0
    for k, v in ipairs (tbl.rewardLayerArray or {}) do
        for key, value in ipairs (v) do
            if value.type == "1" then -- 道具
                value.type = 0
            else 
                value.type = 5
            end
            value.isGet = value.reward == "1"
            value.showGet = value.reward == "1"
            value.num = atoi(value.num)
            local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","goods",value.itemId,"color")) or 0
            value.quality = quality
            table.insert(items, value)
            if value.showGet then
                getRewardNum = getRewardNum + 1
            end
        end
    end
    
    table.sort(items, function(a, b)
        if a.quality == b.quality then
            return atoi(a.itemId) > atoi(b.itemId)
        else
            return a.quality > b.quality
        end
    end)
    self.ui.m_lbSpe4:setString(getLang("52631473", getRewardNum, #items))
    
    runTimeDelayFunc(self, function()
        PVEMapBuildCtl:addItemNode(self.ui.m_nodeItem, items, 0)
    end, 0.01)
end

function PVEDungeonView:onEnter()
    gNotifierCenter:listen("PVEDungeonView:updateView", self.refreshView, self)
    gNotifierCenter:listen("PVEUserData_Update", self.refreshNode, self)
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
end

function PVEDungeonView:onExit()
    gNotifierCenter:ignoreScope(self)
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
end

function PVEDungeonView:onClickBtnBack()
    local confirm = function() 
        PVEExploreCtl:reqExploreFinish(1)
        self:closeSelf()
    end

    YesNoDialog:show(getLang("52631476"), confirm)
end

function PVEDungeonView:onClickBtnClose()
    self:onClickBtnBack()
end

function PVEDungeonView:createTableView()
	self.ui.m_layerGrid:removeAllChildren()
	local listSize = self.ui.m_layerGrid:getContentSize()
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
	delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
	delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
	delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

	self.m_tableView = require("game.utility.TableViewMultiCol").new(listSize)
	self.m_tableView:setDelegate(delegate)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.ui.m_layerGrid:addChild(self.m_tableView)
    self.m_tableView:setTouchEnabled(false)
	self.m_tableView:reloadData()
end

function PVEDungeonView:gridAtIndex(tab, idx)
	if (idx >= #self.m_data) then return end
	local cell = tab:dequeueGrid()
	local data = self.m_data[idx + 1]

	if (cell) then
		local node = cell:getChildByTag(666)
		if node then node:setData(idx, data) end
	else
	 	local node = PVEDungeonBoxCell:create(idx, data)
		node:setTag(666)
		cell = cc.TableViewCell:create()
		node.newParentNode = self.ui.m_layerGrid
		cell:addChild(node)
	end

	return cell
end

function PVEDungeonView:numberOfCellsInTableView(tab)
	local cellNum = #self.m_data
	return math.floor(cellNum /5 + (cellNum % 5 == 0 and 0 or 1))
end

function PVEDungeonView:numberOfGridsInCell(tab)
	return 5
end

function PVEDungeonView:gridSizeForTable(tab)
	return 100, 100
end

function PVEDungeonView:refreshNode(aniTbl)
    self:initTxtAniConfig()
    if not table.isNilOrEmpty(aniTbl) then
        for k, v in pairs(self.txtAniConfig) do
            for key, value in ipairs(aniTbl) do
                if value.key == k and value.add ~= 0 then
                    self:createTxtFlyAni(value.add, v, value.origin, v.delay)
                end
            end
        end
    end
end

function PVEDungeonView:initTxtAniConfig()
    if table.isNilOrEmpty(self.txtAniConfig) then
        self.txtAniConfig = {
            exp = {
                numPic = "pve_blue_num_",
                icon = "pve_num_ani_bg_01",
                delay = 1,
            },
            hp = {
                numPic = "PVE_blood_",
                icon = "PVE_blood_HP",
                delay = 0,
            },
        }
    end
end

function PVEDungeonView:createTxtFlyAni(num, aniConfig, origin, delay)
    local dy = cc.DelayTime:create(delay)
    local numNode = self:createNumNode(num, aniConfig)
    numNode:setVisible(false)
    self.ui.m_nodeTxtAni:addChild(numNode)

    local scaleTo = cc.ScaleTo:create(0.5, 1.5)
    local cb1 = function ()
        numNode:setVisible(true)
    end
    local cf1 = cc.CallFunc:create(cb1)
    local cb2 = function ()
        numNode:removeFromParent()
    end
    local cf2 = cc.CallFunc:create(cb2)

    local seq = {dy, cf1, scaleTo, cf2}
    numNode:runAction(cc.Sequence:create(unpack(seq)))
end

function PVEDungeonView:createNumNode(num, aniConfig)
    local node = cc.Node:create()
    local sprBg = utils.getSafeSprite("pve_num_ani_bg_03.png", "blankFrame.png")
    node:addChild(sprBg)
    local sprIcon = utils.getSafeSprite(aniConfig.icon .. ".png", "blankFrame.png")
    sprIcon:setScale(0.8)
    node:addChild(sprIcon)
    local numTbl = {}
    local fig = num > 0 and "add" or "minis"
    num = math.abs(num)
    while num > 0 do
        local perNum = num % 10
        num = math.floor(num / 10)
        table.insert(numTbl, tostring(perNum))
    end
    table.insert(numTbl, fig)

    for k=#numTbl, 1, -1 do
        local picName = string.format("%s%s.png", aniConfig.numPic, numTbl[k])
        local spr = utils.getSafeSprite(picName, picName)
        spr:setScale(0.5)
        spr:setPositionX(((#numTbl+1)/2-k)*20)
        node:addChild(spr)
    end
    sprIcon:setPositionX(-(#numTbl+1)*20/2-15)
    return node
end

--PVEMiniMapBuildCell 
function PVEDungeonBoxCell:create(idx, data)
	local node = PVEDungeonBoxCell.new()
	if node:initNode(idx, data) then
		return node
	end
end

function PVEDungeonBoxCell:initNode(idx, data)
	local ccbUri = "PVEDungeonBoxCell.ccbi"
	local proxy = cc.CCBProxy:create()
	local node = CCBReaderLoad(ccbUri, proxy, self)
	self:setContentSize(node:getContentSize())
	self:addChild(node)
	self:setData(idx, data)

	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
    touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
    
	self:registerScriptHandler(onNodeEvent)

	return true
end

function PVEDungeonBoxCell:setData(idx, data)
    self.m_sprSelected:setVisible(true)
    self.parentIns = data.parentIns
    self.m_nodeAni:removeAllChildren()
    self.m_sprBg:setScale(CELL_HEIGHT/self.m_sprBg:getContentSize().width)
	self.data = data
	self.boxType = tonumber(data.boxType) or -1
    self.boxStatus = tonumber(data.boxStatus) or -1
    self.picType = PIC_TYPE.UNEXPLORE
    self.boxIndex = idx
    self.m_lbTili:setString(idx)    
    self:updatePicType()
    self:setBoxPicByType(self.picType)
end

function PVEDungeonBoxCell:updatePicType()
    if self.boxType == BOX_TYPE.FREE then
        self.picType = PIC_TYPE.BLANK
    elseif self.boxType == BOX_TYPE.REWARD then
        self.picType = PIC_TYPE.REWARD
    elseif self.boxType == BOX_TYPE.MONSTER then
        if self.boxStatus == BOX_STATUS.WIN then
            self.picType = PIC_TYPE.NORMARL_MONSTER_DEAD
        elseif self.boxStatus == BOX_STATUS.FAIL then
            self.picType = PIC_TYPE.PLAYER_UNDEAD
        elseif self.boxStatus == BOX_STATUS.DIE then
            self.picType = PIC_TYPE.PLAYER_DEAD
        end
    else
        if self.boxStatus == BOX_STATUS.WIN 
        or self.boxStatus == BOX_STATUS.NEXT then
            self.picType = PIC_TYPE.BOSS_MONSTER_DEAD
            if self.parentIns.isLastLayer then
                self.picType = PIC_TYPE.LAST_LAYER
            end
        elseif self.boxStatus == BOX_STATUS.FAIL then
            self.picType = PIC_TYPE.PLAYER_UNDEAD
        elseif self.boxStatus == BOX_STATUS.DIE then
            self.picType = PIC_TYPE.PLAYER_DEAD
        end
    end
end

function PVEDungeonBoxCell:setBoxPicByType(picType)
    local picStr = picType
    if picType == PIC_TYPE.UNEXPLORE then
        picStr = PIC_TYPE.UNEXPLORE .. "_" .. math.random(1, 5)
    end
    local spr = CCLoadSprite:call("getSF", string.format("PVE_S3_box_%s.png", tostring(picStr)))
    if spr then
        self.m_sprSelected:setSpriteFrame(spr)
        self.m_sprSelected:setScale((CELL_HEIGHT - 5)/self.m_sprSelected:getContentSize().width)
    end

    self:showShakeAni(picType)
end
	
function PVEDungeonBoxCell:getParentNode()
	if self.newParentNode then 
		return self.newParentNode
	end
	return nil
end

function PVEDungeonBoxCell:showOpenAni(params)
    local index = tonumber(params.index) or -1
    local boxType = tonumber(params.boxType) or -1
    if self.boxIndex == index then
        local ani = nil
        local delayTime = 0.5
        if boxType == BOX_TYPE.REWARD then
            ani = self:createSpine('ramadan_boxAni.json', 'animation','sk_Ramadan_box.atlas')
            delayTime = 1
        elseif boxType == BOX_TYPE.MONSTER
        or boxType == BOX_TYPE.BOSS then
            self:setBoxPicByType(PIC_TYPE.MONSTER_UNDEAD)
            ani = self:createSpine('skinparticle/pveFight.json', 'animation','sk_pveFight.atlas')
            delayTime = 1
        end

        self.boxType = boxType
        self.boxStatus = tonumber(params.boxStatus) or -1
        self:updatePicType()
        if ani then
            self.parentIns.hasAni = true
            ani:setScale(0.2)
            self.m_nodeAni:addChild(ani)
        end

        self:stopAllActions()
        self:runAction(utils.getDelayAction(delayTime,function ()
            self.m_nodeAni:removeAllChildren()
            self:setBoxPicByType(self.picType)
            self.parentIns.hasAni = false
        end))
    end
end

function PVEDungeonBoxCell:showShakeAni(picType)
    if picType ~= PIC_TYPE.UNEXPLORE 
    and picType ~= PIC_TYPE.BLANK then
        local _rt0 = cc.RotateTo:create(0.01, 0)
        local _rt1 = cc.RotateBy:create(0.1, 15)
        local _rt2 = cc.RotateBy:create(0.1, -30)
        local _rt3 = cc.RotateBy:create(0.1, 22)
        local _rt4 = cc.RotateBy:create(0.1, -14)
        local _rt5 = cc.RotateBy:create(0.1, 7)
        local _dt = cc.DelayTime:create(3)
        local _seq = cc.Sequence:create(_rt0, _rt1, _rt2, _rt3, _rt4, _rt5, _dt)
        self.m_sprSelected:runAction(_seq)
    end
end

function PVEDungeonBoxCell:createSpine(json,aniName,atlas)
	local animationObj = nil
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local json = rootPath ..json
	local atlas = rootPath ..atlas
	if cc.FileUtils:getInstance():isFileExist(json) and cc.FileUtils:getInstance():isFileExist(atlas) then
		animationObj = IFSkeletonAnimation:call("create", json, atlas)
		if animationObj then
			animationObj:setToSetupPose()
            if aniName then
                animationObj:setAnimation(0, aniName, true) --初始状态都是待机
            end
		end
	end
	return animationObj
end

function PVEDungeonBoxCell:onEnter()
    gNotifierCenter:listen("PVEDungeonBoxCell:showOpenAni", self.showOpenAni, self)
end

function PVEDungeonBoxCell:onExit()
    gNotifierCenter:ignoreScope(self)
end

function PVEDungeonBoxCell:onTouchBegan(x, y)
	local node = self:getParentNode()
	if (not node) then return false end

    if self.parentIns 
    and (self.parentIns.hasAni 
        or self.parentIns.isSingleTouch) then
            return false
    end

	if (isTouchInside(node, x, y) and isTouchInside(self.m_sprBg, x, y)) then
		self.m_touchPoint = ccp(x, y)
        self.parentIns.isSingleTouch = true
		self:setScale(0.95)
		return true
	end
	return false
end

function PVEDungeonBoxCell:onTouchEnded(x, y)
	local node = self:getParentNode()
	if (not node) then return end
	self:setScale(1.0)
    self.parentIns.isSingleTouch = false
	if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
	if (not isTouchInside(node, x, y)) then return end
	if (isTouchInside(self.m_sprBg, x, y)) then
        local function confirm()
            PVEExploreCtl:reqOpenDungeonBox(self.boxIndex)
        end
        if self.picType == PIC_TYPE.BOSS_MONSTER_DEAD
        and not self.parentIns.isLastLayer then
            YesNoDialog:show(getLang("52631477"), confirm)
        elseif self.picType == PIC_TYPE.UNEXPLORE then
            confirm()
        end
	end
end

return PVEDungeonView
