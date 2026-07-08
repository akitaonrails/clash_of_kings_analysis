local FestivalActCakeWarCtr = class('FestivalActCakeWarCtr')

-------------------------------消息协议-------------------------------

--打开页面数据请求
local FestivalActCakeWarCmd = class('FestivalActCakeWarCmd', LuaCommandBase)
function FestivalActCakeWarCmd.create(actID)
    local ret = FestivalActCakeWarCmd.new()
    ret:initWithName('festivalview.data')
    ret:putParam('activityId', CCString:create(actID))
    ret:send()
end
function FestivalActCakeWarCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    -- dump(tbl, 'FestivalActCakeWarCmd:handleReceive')
    if type(tbl) == 'boolean' then
        return tbl
    end
    FestivalActCakeWarCtr.getInstance():parseData(tbl)
    return true
end

---吃蛋糕
local FestivalActCakeWarEatCmd = class('FestivalActCakeWarEatCmd', LuaCommandBase)
function FestivalActCakeWarEatCmd.create(actID)
    local ret = FestivalActCakeWarEatCmd.new()
    ret:initWithName('festivalview.taste_cake')
    ret:putParam('activityId', CCString:create(actID))
    ret:send()
end
function FestivalActCakeWarEatCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == 'boolean' then
        return tbl
    end
    -- dump(tbl, 'FestivalActCakeWarEatCmd:handleReceive-0000-----')
    FestivalActCakeWarCtr.getInstance():parseEatCakeDate(tbl)
    return true
end

---扔蛋糕

local FestivalActCakeWarThrowCmd = class('FestivalActCakeWarThrowCmd', LuaCommandBase)
function FestivalActCakeWarThrowCmd.create(index, marchType)
    local ret = FestivalActCakeWarThrowCmd.new()
    ret:initWithName('world.march')
    ret:putParam('point', CCInteger:create(atoi(index)))
    ret:putParam('type', CCInteger:create(atoi(marchType)))

    ret:send()
end
function FestivalActCakeWarThrowCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == 'boolean' then
        return tbl
    end
    --FestivalActCakeWarCtr.getInstance():parseEatCakeDate(params)
    return true
end

-------------------------------消息协议 end-------------------------------
local _instance = nil

function FestivalActCakeWarCtr.getInstance()
    if _instance == nil then
        _instance = FestivalActCakeWarCtr.new()
    end
    return _instance
end

function FestivalActCakeWarCtr:ctor()
    self.state = 0
    self.eatCount = 0
    self.bulletCount = 0
    self.bulletAllCount = 0
    self.leftTime = 0
    local eatLimit = CCCommonUtilsForLua:call('getPropByIdGroup', 'activity_panel', '57417', 'eatLimit') or '0'
    self.eatLimit = tonumber(eatLimit)
end

function FestivalActCakeWarCtr:reqData(actID)
    FestivalActCakeWarCmd.create(actID)
end

function FestivalActCakeWarCtr:parseData(tbl)
    -- dump(tbl, 'FestivalActCakeWarCtr:parseData----')
    if tbl.state then
        self.state = tonumber(tbl.state)
    end

    if tbl.count then
        self.eatCount = tonumber(tbl.count)
    end

    if tbl.bullet then
        self.bulletAllCount = tonumber(tbl.bullet)
    end

    if tbl.time then --进入品尝阶段倒计时
        self.leftTime = tonumber(tbl.time)
	end
	
	if tbl.endTime then --进入准备阶段倒计时
		self.leftTime = tonumber(tbl.endTime)
	end

    CCSafeNotificationCenter:postNotification('FestivalActCakeWar_refresh')
end

function FestivalActCakeWarCtr:reqEatData(actID)
    if self.eatCount >= self.eatLimit then
        return
    end
    FestivalActCakeWarEatCmd.create(actID)
end

function FestivalActCakeWarCtr:parseEatCakeDate(tbl)
    -- dump(tbl, 'FestivalActCakeWarCtr:parseEatCakeDate----')

    if tbl.count then
        self.eatCount = tonumber(tbl.count)
    end

    if tbl.bullet then
        self.bulletCount = tonumber(tbl.bullet)
        self.bulletAllCount = self.bulletAllCount + self.bulletCount
    end
    self.state = 3
    CCSafeNotificationCenter:postNotification('FestivalActCakeWar_refresh')

    --吃蛋糕提示
    local data = {}
    data.num = self.bulletCount
    local view = Drequire('game.FestivalActivities.FiveAnniversary.FestivalActCakeWarGetCakeTip'):create(data)
    PopupViewController:addPopupView(view)
end

function FestivalActCakeWarCtr:reqThrowCake(index, marchType)
    FestivalActCakeWarThrowCmd.create(index.marchType)
end

return FestivalActCakeWarCtr
