
local ChristmasSockRewardCell = class("ChristmasSockRewardCell", cc.TableViewCell)
function ChristmasSockRewardCell:create()
    local ret = ChristmasSockRewardCell.new()
    if ret:init() == false then
        return nil
    end
    return ret
end

local CellSize = CCSize(60, 60)
function ChristmasSockRewardCell:init()
    --初始化界面
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/ChristmasSockRwdCell.ccbi"
    self.m_bIsPad = m_bIsPad
    local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
    if nodeccb == nil then
    	return false
    end
    self:setContentSize(CellSize)
    self:addChild(nodeccb)
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	-- 注册事件
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then	
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
    return true
end

function ChristmasSockRewardCell:refreshCell(data,index)
    self.m_idx = index
    local reward = string.split(data,";")
    self.m_itemId = reward[1]
    self.m_iconSpNode:removeAllChildren()
	self.m_iconNumLabel:setString("")
    local itemData = {}
    itemData.type = 0
    itemData.itemId = self.m_itemId
    itemData.desScale = 1
    itemData.num = reward[2]
    LibaoCommonFunc.createItemInfoShow(itemData, self.m_iconSpNode, 65, nil, self.m_iconNumLabel, nil, self.isReceive)
end

function ChristmasSockRewardCell:setSelect(state)
    self.m_particleNode:removeAllChildren()
	if state == 1 then
       self:initParticle()
    end
end

-- 初始化例子特效
function ChristmasSockRewardCell:initParticle()
    local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json = dpath .."sockRewardSelec.json"
    local atlas = dpath .. "sk_sockRewardSelect.atlas" 
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)   
        self.m_particleNode:addChild(self.animationObj,65535)
        self.animationObj:setAnimation(0, "animation", true)
        self.animationObj:setScale(0.4)
        --local size = self.ui["m_greetingSp"..self.m_blessDialogId]:getContentSize()
        self.animationObj:setPosition(cc.p(0,0))
    end
    -- self.m_particleNode:removeAllChildren()
    -- self:createParticle(1,movePos1,movePos2)
    -- self:createParticle(3,movePos1,movePos2)
end
-- 创建粒子特效
function ChristmasSockRewardCell:createParticle(index,movePos1,movePos2)
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/skinparticle/"  
    local particle = ParticleController:call("createParticleForLua", rootPath.."WZKuangLIzi.plist")
    if particle then 
        local pos = cc.p(self["m_particleNode"..index]:getPositionX(),self["m_particleNode"..index]:getPositionY())
        particle:setScale(1)
        particle:setPosition(pos)
        self.m_particleNode:addChild(particle, -1)
        local posTbl = {}
        for i = 1, 4, 1 do
            local idx = index + i > 4 and (index + i)%4 or index + i
            local pos = cc.p(self["m_particleNode"..idx]:getPositionX(),self["m_particleNode"..idx]:getPositionY())
            table.insert(posTbl,pos)
        end
        
        local moveto1 = cc.MoveTo:create(0.5, posTbl[1])
        local moveto2 = cc.MoveTo:create(0.5, posTbl[2])
        local moveto3 = cc.MoveTo:create(0.5, posTbl[3])
        local moveto4 = cc.MoveTo:create(0.5, posTbl[4])
        local callFunc = cc.CallFunc:create(function ( ... )
            self:initParticle()
        end)
        local sequence = cc.Sequence:create(moveto1,moveto2,moveto3,moveto4,callFunc)
        particle:runAction(sequence)
    end
end

function ChristmasSockRewardCell:onTouchBegan(x, y)
    if isTouchInside(self.m_touchNode, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end
end

function ChristmasSockRewardCell:onTouchEnded(x, y)
    if isTouchInside(self.m_touchNode, x, y) and self.m_touchPoint~= nil and (ccpDistance(ccp(x, y), self.m_touchPoint) < 20) then
        CCSafeNotificationCenter:postNotification("SELECT_CALLBACK", CCString:create(self.m_itemId))
    end
end

function ChristmasSockRewardCell:onEnter()
end

function ChristmasSockRewardCell:onExit()
end
return ChristmasSockRewardCell