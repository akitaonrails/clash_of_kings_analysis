ProtectorRange = class("ProtectorRange", function (  )
	-- return cc.Sprite:createWithSpriteFrameName("ArrowTower_blue.png")
	local frame = CCLoadSprite:call("loadResource", "ArrowTower_blue.png")
	return CCSpriteBatchNode:createWithTexture(frame:getTexture())
end)

function ProtectorRange:ctor( range )
	MyPrint("ProtectorRange:ctor ", range)
	self.range = range
	-- self:setOpacity(0)
	self:setAnchorPoint(cc.p(0, 0))
	MyPrint("sprite sprite sfd")
	local frame = CCLoadSprite:call("loadResource", "ArrowTower_blue.png")

	if nil == frame then
		return
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX((i - 1) * 256 * 0.5)
		spr:setPositionY((range - i) * 128 * 0.5)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX((i - 1) * 256 * 0.5)
		spr:setPositionY(-(range - i) * 128 * 0.5)
		spr:setScaleY(-1)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX(-(i - 1) * 256 * 0.5)
		spr:setPositionY((range - i) * 128 * 0.5)
		spr:setScaleX(-1)
		self:addChild(spr)
	end

	for i=1,range do
		local spr = cc.Sprite:createWithSpriteFrame(frame)
		spr:setAnchorPoint(cc.p(0.5, 0.5))
		spr:setPositionX(-(i - 1) * 256 * 0.5)
		spr:setPositionY(-(range - i) * 128 * 0.5)
		spr:setScaleX(-1)
		spr:setScaleY(-1)
		self:addChild(spr)
	end
end

require("game.protector.ProtectorController")

function createDefensorTileCity(index)
	local world = WorldMapView:call("instance")
	if nil == world then
		return nil
	end
	local cityInfo = WorldController:call("getCityInfoByIndex", index)
	if nil == cityInfo then
		return nil
	end

	if cityInfo:getProperty("cityType") ~= WorldCityType.DEFENSOR then
		return nil
	end

	local luaData = cityInfo:call("getLuaData")
	if nil == luaData then
		return nil
	end

	local uid = luaData:valueForKey("uid"):getCString()
    local uname = luaData:valueForKey("n"):getCString()
    local pic = luaData:valueForKey("pic"):getCString()
    -- local picVer = luaData:objectForKey("picVer"):getValue()
    local picVer = 0
    if luaData:objectForKey("picVer") then
    	picVer = luaData:objectForKey("picVer"):getValue()
    end
    local allianceId = luaData:valueForKey("a"):getCString()
	local defensorId = luaData:valueForKey("di"):getCString()

	local defensorInfo = ProtectorController.getInstance():getProtectorInfoById(defensorId)
	if nil == defensorInfo then
		return nil
	end

	local monsterInfo = defensorInfo:getMonsterInfo()
	if nil == monsterInfo then
		return nil
	end

	local pos = cityInfo:call("GetPositionInMap")

	local monsterId = defensorInfo:getMonsterId()
	local monsterLv = tostring(monsterInfo:call("getLevel"))

	local bDead = luaData:objectForKey("dead")
	local bAttack = luaData:objectForKey("fight")
	if bAttack and bAttack:getValue() == true then
		if bDead and bDead:getValue() == true then
			world:call("addBatchItem", BatchTagType.MonsterDead, index, CCString:create(monsterId))
		else
			world:call("addBatchItem", BatchTagType.MonsterAttack, index, CCString:create(monsterId))
		end
	else
		world:call("addBatchItem", BatchTagType.MonsterBreath, index, CCString:create(monsterId))
	end

	world:call("addBatchItem", BatchTagType.Shadow, index)

	local ret = CCArray:create()

	if monsterLv ~= "" then
		world:call("addBatchItem", BatchTagType.MonsterProBG1, index)
		local lv = CCLabelBatch:call("create", monsterLv, world:call("getLabelNode"))
		if nil ~= lv then
			lv:setScale(0.8)
			lv:setColor(cc.c3b(255, 235, 180))
			lv:setPosition(cc.p(pos.x - 45, pos.y - 55))
			ret:addObject(lv)
		end
	end

	-- 152241  {0}的{1}
	local nameText = cc.Label:create()
    world:call("getUnBatchLabelNode"):addChild(nameText)
    nameText:setColor(cc.c3b(225, 174, 101))
    nameText:setSystemFontSize(17)
    nameText:setAnchorPoint(cc.p(0, 0.5))
    nameText:setPosition(cc.p(-20 + pos.x, -55 + pos.y))
    nameText:setString(monsterInfo:call("getName"))
    ret:addObject(nameText)

    local userNameLabel = cc.Label:create()
    world:call("getUnBatchLabelNode"):addChild(userNameLabel)
    userNameLabel:setColor(cc.c3b(225, 174, 101))
    userNameLabel:setSystemFontSize(17)
    userNameLabel:setAnchorPoint(cc.p(0, 0.5))
    userNameLabel:setPosition(cc.p(-20 + pos.x, -75 + pos.y))
    userNameLabel:setString(uname)
    ret:addObject(userNameLabel)

    local myUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    if myUid == uid then
    	local range = ProtectorRange.new(defensorInfo:getRange())
	    range:setPosition(pos)
	    world:call("getCityBatchNode"):addChild(range, -1)
	    ret:addObject(range)
    end

	return ret
end

