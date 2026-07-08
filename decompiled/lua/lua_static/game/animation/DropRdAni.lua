DropRdAni = class("DropRdAni", 
	function()
		return cc.Node:create()
	end
)
DropRdAni.__index = DropRdAni

function DropRdAni:create(_type)
	local ani = DropRdAni.new()
	if ani:initAni(_type) then
		return ani
	end
end

function DropRdAni:initAni(_type)
	self.m_ptArray = { }
	math.randomseed(os.time())
	
	local node = cc.Node:create()
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	node:registerScriptHandler(onNodeEvent)

	self:addChild(node)

	--local winSize = cc.Director:getInstance():getIFWinSize()
	--self:setPosition(winSize.width / 2, 0)

	local picName = ""
	self.musicName = ""
	self.cellName = ""

	local sprCnt = 5
	local dt = 0.1

	if (_type == RewardTypeConfig.R_GOLD) then
		picName = "ActivitiesCoin"
        self.cellName = "ActivitiesCoin"
        sprCnt = 7
        self.musicName = "ui_reward"
        dt = 0.05
    elseif (_type == RewardTypeConfig.R_WOOD) then
    	picName = "Wood"
    	self.cellName = "wood"
    	self.musicName = "ui_woodreward"
    elseif (_type == RewardTypeConfig.R_FOOD) then
    	picName = "Food"
    	self.cellName = "food"
    	self.musicName = "ui_foodreward"
    elseif (_type == RewardTypeConfig.R_IRON) then
    	picName = "Iron"
    	self.cellName = "Iron"
    	self.musicName = "harvest_iron"
    elseif (_type == RewardTypeConfig.R_STONE) then
    	picName = "Stone"
    	self.cellName = "Stone"
    	self.musicName = "harvest_mithril"
    end

    return true
end

function DropRdAni:onEnter()
	--self:onAssignCCBMemberVariable()
	self:onPlayDrop()

	local function callback()
		self:onDelete()
	end
	performWithDelay(self, callback, 3.0)

	local function playMusic()
		self:onPlayMusic()
	end
	self.m_entryId = self:getScheduler():scheduleScriptFunc(playMusic, 0.2, false)
end

function DropRdAni:onExit()
	self:getScheduler():unscheduleScriptEntry(self.m_entryId)
	self = nil
end

function DropRdAni:onDelete()
	self:delayRemoveFromParent()
end

function DropRdAni:onPlayMusic()
	if (self.musicName ~= "") then
		SoundController:call("sharedSound"):call("playEffects", self.musicName)
	end
end

function DropRdAni:onPlayDrop()
	self.m_ptArray = { }

	local constPt = 320
	local tmpPtx = constPt
	local tmpPty = 500
	for i = 1, 7, 1 do
		tmpPtx = constPt - 40 * (i - 1)
		tmpPty = 100 - 10 * (i - 1)
		for j = 0, i - 1, 1 do
			local offx = math.random(0, 40) - 20
			local offy = math.random(0, 40) - 20
			--print("offx, offy", offx, offy)
			local rx = tmpPtx + j * 80 + offx
			local ry = tmpPty + offy
			self.m_ptArray[#self.m_ptArray + 1] = {rx, ry}
		end
	end

	local seq = cc.DelayTime:create(0)

	local len = #self.m_ptArray
	local arr = CCArray:create()
	for i = 0, len - 1, 1 do
		local function callback( )
			self:onDropOneCell(i + 1)
		end

		local func = cc.CallFunc:create(callback)
		local t = math.random(0, 1)
		local delayT = cc.DelayTime:create(0.1 * t)
		seq = cc.Sequence:create(seq, func, delayT)
	end

	self:runAction(seq)
	return
end

function DropRdAni:onAssignCCBMemberVariable()
	local prefix = "m_dropNode"
	for i = 1, 18, 1 do
		local dropNode = self["m_dropNode" .. i]
		if dropNode then
			dropNode:removeAllChildren()
		end
	end
end

function DropRdAni:onDropOneCell(index)
	if (index < #self.m_ptArray) then
		local json = "Spine/World/DropRdCCB.json"
		local atlas = "Imperial/Imperial_30.atlas"
		local skAni = IFSkeletonAnimation:call("create", json, atlas)
	
		if (CCCommonUtilsForLua:isIosAndroidPad()) then
			skAni:setPosition(ccp(self.m_ptArray[index][1] + 75, self.m_ptArray[index][2] + 800))
		else
			skAni:setPosition(ccp(self.m_ptArray[index][1] + 30, self.m_ptArray[index][2] + 600))
		end

		self:addChild(skAni)
		skAni:setAnimation(0, self.cellName, false)
	end
end
