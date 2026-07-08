MyPrint("ahahahahah")
local ResCutDownShow = class("ResCutDownShow", function (  )
	return cc.Node:create()
end)




local function getOccupyMarchId( cityIndex )
	-- MyPrint("cityIndex :: ", cityIndex)
	local node = cc.Node:create()
	local marchUuid = ""
    local function func( marchInfo )
        -- MyPrint("hahahahah ", marchInfo)
        -- MyPrint("stateType  ", marchInfo:getProperty("stateType"))
        -- MyPrint("endPointIndex ", marchInfo:getProperty("endPointIndex"))
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
            and marchInfo:getProperty("endPointIndex") == cityIndex
            then
            MyPrint("hashas")
            marchUuid = marchInfo:getProperty("uuid")
            return false
        end

        return true
    end
    local handler = node:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return marchUuid
end

local function getOccupyMarchInfo( cityIndex )
	local marchUuid = getOccupyMarchId(cityIndex)
	-- MyPrint("getOccupyMarchInfo", marchUuid)
	return WorldController:call("getWorldMarchInfoByUuid", marchUuid)
end


function ResCutDownShow:ctor( index )
	self.index = index

	local spr = CCLoadSprite:call("createSprite", "frame_02png.png")
	spr:setScaleX(1)
	spr:setScaleY(0.6)
	self:addChild(spr)

	local label = cc.Label:create()
    label:setAnchorPoint(cc.p(0.5, 0.5))
    label:setSystemFontSize(18)
    label:setColor(cc.c3b(255, 234, 188))
    label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    label:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    self:addChild(label)
    self.label = label

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function ResCutDownShow:onEnter(  )
	self:onEnterFrame()
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
		self:onEnterFrame()
	end, 0.1, false))
end

function ResCutDownShow:onExit(  )
	self:getScheduler():unscheduleScriptEntry(self.entry)
end

function ResCutDownShow:onEnterFrame(  )
	local info = getOccupyMarchInfo(self.index)
	if nil == info then
		self.label:setString("00:00:00")
		return
	end
	local now = GlobalData:call("getTimeStamp")
	local left = info:getProperty("occupyEndTime") / 1000 - now
	left = math.max(0, left)
	self.label:setString(format_time(left))
end

function addNewResBattleUnders( index )
	MyPrint("local function addNewResBattleUnders", index)
	local world = WorldMapView:call("instance")
	if nil == world then
		return nil
	end
	local cityInfo = WorldController:call("getCityInfoByIndex", index)
	if nil == cityInfo then
		return nil
	end

	if cityInfo:getProperty("cityType") ~= WorldCityType.NewResourceBattleTile then
		return nil
	end

	local luaData = cityInfo:call("getLuaData")
	if nil == luaData then
		return nil
	end

	CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

	local ret = CCArray:create()

	local resId = luaData:valueForKey("t1"):getCString()
	local isHasRes = luaData:objectForKey("resInitValue"):getValue() > 0
	MyPrint("resId ", resId)
	local pos = cityInfo:call("GetPositionInMap")

	-- local picPosition = CCCommonUtilsForLua:call("getPropById", resId, "position")
	-- picPosition = string.split(picPosition, ";")
	-- if #picPosition < 2 then
	-- 	picPosition = {0, 0}
	-- end
	-- local picStr = CCCommonUtilsForLua:call("getPropById", resId, "pic") .. ".png"
	local picStr = "goodsResBg.png"
	MyPrint("picStr ", picStr)
	local under = CCLoadSprite:call("createSprite", picStr)
	under:setAnchorPoint(cc.p(0, 0))
	under:setTag(index)
	under:setPosition(cc.p(pos.x - 128, pos.y - 64 ))
	ret:addObject(under)
	world:call("getCityBatchNode"):addChild(under, index)
	local iconstr = CCCommonUtilsForLua:call("getPropById", resId, "icon") .. ".png"
	-- iconstr = "bad_stone_8.png"
	local icon = CCLoadSprite:call("createSprite", iconstr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
	icon:setPosition(cc.p(under:getPositionX() + 122, under:getPositionY() + 110))
	CCCommonUtilsForLua:call("setSpriteMaxSize", icon, 66, true)
	ret:addObject(icon)
	world:call("getCityBatchNode"):addChild(icon, index)

	local marchInfo = getOccupyMarchInfo(index)
	if marchInfo then
		-- 显示倒计时
		local cutDown = ResCutDownShow.new(index)
		cutDown:setPosition(cc.p(pos.x, pos.y - 30))
		cutDown:setLocalZOrder(index * 10)
		ret:addObject(cutDown)
		world:call("getCityBatchNode"):addChild(cutDown, index)

		-- 显示倍数
		-- world:call("addBatchItem", 86, index)

		local under = CCLoadSprite:call("createSprite", "res_battle_mapbg.png")
		under:setAnchorPoint(cc.p(0.5, 0.5))
		under:setPosition(cc.p(pos.x + 40, pos.y + 20))
		ret:addObject(under)
		world:call("getCityBatchNode"):addChild(under, index)

		local multi = "×" .. CCCommonUtilsForLua:call("getPropById", resId, "multi")
		local label = CCLabelBatch:call("create", multi, world:call("getLabelNode"))
		label:setScale(1.5*0.8)
		label:setPosition(cc.p(under:getPositionX(), under:getPositionY()))
		ret:addObject(label)

		MyPrint("000--")
		local par1 = ParticleController:call("createParticle", "ProductsXble1_0")
		local par2 = ParticleController:call("createParticle", "ProductsXble1_1")
		par1:setPosition(cc.p(pos.x, pos.y - 30))
		par2:setPosition(cc.p(pos.x, pos.y - 30))
		local parnode = world:call("getParNode1")
		parnode:addChild(par1, index)
		-- parnode:addChild(par2, index)

		local par3 = ParticleController:call("createParticle", "ProductsXble1_2")
		local par4 = ParticleController:call("createParticle", "ProductsXble1_3")
		par3:setPosition(cc.p(label:getPositionX(), label:getPositionY()))
		par4:setPosition(cc.p(label:getPositionX(), label:getPositionY()))
		par3:setScale(1.2)
		par4:setScale(1.2)
		parnode:addChild(par3, index)
		-- parnode:addChild(par4, index)

		ret:addObject(par1)
		-- ret:addObject(par2)
		ret:addObject(par3)
		-- ret:addObject(par4)

	else

		local obj = ActivityController:call("getActObj", "57158")
		local add = false
		if obj then
			if obj.state == 0 or obj.state == 1 then
				add = true
			elseif obj.state == 2 then
				if isHasRes == false then
					add = true
				end
			end
		end
		if add then
			-- 添加保护罩
			local spr = nil
			--【Awen】彩虹罩
			if CCCommonUtilsForLua:isFunOpenByKey("rainbow_cover") then
				spr = CCLoadSprite:call("createSprite", "protect_caise.png")
			else
				spr = CCLoadSprite:call("createSprite", "protect.png")
			end
			spr:setScale(0.5)
			spr:setOpacity(155)
			spr:setPosition(cc.p(pos.x, pos.y + 50))
			local sequence = cc.Sequence:create(cc.DelayTime:create(1.2), cc.FadeTo:create(0.6, 255), cc.DelayTime:create(0.6), cc.FadeTo:create(1.2, 155))
			spr:runAction(sequence)
			spr:setLocalZOrder(index)
			world:call("getCityBatchNode"):addChild(spr, index)
			ret:addObject(spr)
		end

		
		-- local parnode = world:call("getParNode1")
		-- local par1 = ParticleController:call("createParticle", "ProductsXble2_0")
		-- local par2 = ParticleController:call("createParticle", "ProductsXble2_1")
		-- par1:setPosition(cc.p(pos.x, pos.y - 30))
		-- par2:setPosition(cc.p(pos.x, pos.y - 30))
		-- -- parnode:addChild(par1, index)
		-- parnode:addChild(par2, index)
		-- -- ret:addObject(par1)
		-- ret:addObject(par2)
	end

	return ret
end