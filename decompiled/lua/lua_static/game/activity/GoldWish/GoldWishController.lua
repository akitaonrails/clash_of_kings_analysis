
GoldWishController = class("GoldWishController")

_goldWishController = _goldWishController or nil

function GoldWishController:ctor ()
	MyPrint('GoldWishController:ctor')
	self.hasReceivedData = false

    self.endTime = getWorldTime()
    self.actObj = ActivityController:call("getActObj", "57222")
    if self.actObj then
	    self.endTime = tonumber(self.actObj:getProperty("endTime"))
	end
    MyPrint('GoldWish endTime ', self.endTime)

	self.maxGold = 0 -- 玩家可填写的最大金币数
	self.wishGold = 0
	self.getGold = 0
	self.maxGoldCfg = 0 -- 配置的最大金币数，可以选择读取前端配置，但只有这一个数值，为方便，让后端传过来
end

function GoldWishController.isActive ()
    local actObj = ActivityController:call("getActObj", "57222")
    return actObj and true or false
end

function GoldWishController.getInstance ()
	if not _goldWishController then
		_goldWishController = GoldWishController.new()
	end
	return _goldWishController
end

function GoldWishController:isCrossServer ()
    local playerInfo = GlobalData:call("getPlayerInfo")
	return playerInfo and playerInfo:getProperty("crossFightSrcServerId") ~= -1
end

function GoldWishController:sendInfoCmd ()
	-- do
	-- 	self:onInfoRet()
	-- 	return
	-- end
	-- if in other server then
	if self:isCrossServer() then
		return
	end
    Drequire("game.activity.GoldWish.GoldWishCmd")("cmdGoldWish"):send()
end

function GoldWishController:onInfoRet (data)
	-- data = { -- test
	-- 	remainGold = -1,
	-- 	maxGold = 800000,
	-- 	maxGoldCfg = 1000000,
	-- 	wishGold = 0,
	-- 	getGold = 809878}

	self.remainGold = tonumber(data.remainGold or -99) -- 奖池剩余金币 -1 无限制， -99 初始化不正确
	self.maxGold = tonumber(data.maxGold or 0)
	self.wishGold = tonumber(data.wishGold or 0) -- 显示玩家许的数额
	self.getGold = tonumber(data.getGold or 0)
	self.maxGoldCfg = tonumber(data.maxGoldCfg or self.maxGold)
	MyPrint('remainGold', self.remainGold)
	MyPrint('maxGold', self.maxGold)
	MyPrint('maxGoldCfg', self.maxGoldCfg)
	MyPrint('wishGold', self.wishGold)
	MyPrint('getGold', self.getGold)

	self.hasReceivedData = true
	
	CCSafeNotificationCenter:call("postNotification", 'GoldWish:onInfoRet')
end

function GoldWishController:onClaimRet (data)
	-- data = { -- test
	-- 	resultCode = 0,
	-- 	remainGold = 832843,
	-- 	wishGold = 100000,
	-- 	costGold = 10000,
	-- 	getGold = 100300}

	local resCode = tonumber(data.resultCode)
	if 1 == retCode then -- 已无剩余
		-- tip
		return
	elseif 2 == retCode then -- 已许过
		-- tip
		return
	end

	self.remainGold = tonumber(data.remainGold or 0)
	self.wishGold = tonumber(data.wishGold or 0)
	self.getGold = tonumber(data.getGold or 0)
	MyPrint('remainGold', self.remainGold)
	MyPrint('wishGold', self.wishGold)
	MyPrint('getGold', self.getGold)

	local dict = CCDictionary:create() 
    dict:setObject(CCString:create(data.wishGold), 'wishGold')
    dict:setObject(CCString:create(data.getGold), 'getGold')
	CCSafeNotificationCenter:call("postNotification", 'GoldWish:onClaimRet', dict)
end

