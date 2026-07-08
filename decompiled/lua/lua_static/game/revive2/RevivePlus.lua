require("lua_static.initLib")


--墓地复活数据解析
function praseCemetery(dict)
	-- body
	MyPrint("praseCemetery")
	local params = dictToLuaTable(dict)
	-- local params = LuaController:getInstance():getDicLuaData(ref)
	if CEMETERY_INFO == nil then
		CEMETERY_INFO={}
	end
    if params["kingdomCemetery"] ~= nil then
    	MyPrint("praseCemetery___kingdomCemetery___1")
        if CEMETERY_INFO["KINGDOM"] == nil then
    		CEMETERY_INFO["KINGDOM"] = {}
    	end
    	CEMETERY_INFO["KINGDOM"] = params["kingdomCemetery"]
        MyPrint("praseCemetery___kingdomCemetery___11")
    end
    if params["userCemetery"] ~= nil then
    	local tableKeys = table.keys(params["userCemetery"])
    	if table.getn(tableKeys) > 0 then
			MyPrint("praseCemetery___userCemetery___1")
			if CEMETERY_INFO["PLAYER"] == nil then
		    	CEMETERY_INFO["PLAYER"] = {}
		    end
		    CEMETERY_INFO["PLAYER"] = params["userCemetery"]
		end
    	MyPrint("praseCemetery___userCemetery___7")
    end

    for k,v in pairs({"PLAYER", "KINGDOM"}) do
	    if CEMETERY_INFO["PLAYER"] then
            CEMETERY_INFO[v]["detail"] = {}

            local recallData, remainData
            if (v == "PLAYER") then
                recallData = CEMETERY_INFO["PLAYER"]["userCemeteryRecalled"] or {}
                remainData = CEMETERY_INFO["PLAYER"]["userCemeteryRemain"] or {}
            else
                recallData = CEMETERY_INFO["PLAYER"]["kingdomCemeteryRecalled"] or {}
                remainData = CEMETERY_INFO["PLAYER"]["kingdomCemeteryRemain"] or {}
            end

            local recalled = {}
            for k, v in ipairs4ScatteredT(recallData) do
                local t = {
                    army_id = k,
                    num = atoi(v)
                }
                recalled[#recalled + 1] = t
            end
            CEMETERY_INFO[v]["detail"]["recalled"] = recalled

            local remain = {}
            for k, v in ipairs4ScatteredT(remainData) do
                local t = {
                    army_id = k,
                    num = atoi(v)
                }
                remain[#remain + 1] = t
            end
            CEMETERY_INFO[v]["detail"]["remain"] = remain
        end
	end

    if params["activity"] ~= nil then
    	MyPrint("praseCemetery___activity___1")
    	if CEMETERY_INFO["ACT"] == nil then
	    	CEMETERY_INFO["ACT"] = {}
	    end
	    CEMETERY_INFO["ACT"] = params["activity"]
    	MyPrint("praseCemetery___activity___5")
    end
    if params["countDown"] ~= nil then
    	MyPrint("praseCemetery___countDown___1")
    	if CEMETERY_INFO["CD"] == nil then
	    	CEMETERY_INFO["CD"] = {}
	    end
        CEMETERY_INFO["CD"] = params["countDown"]
    	MyPrint("praseCemetery___countDown___3")

    	if CEMETERY_INFO["CD"] ~= nil then
	    	if CEMETERY_INFO["CD"]["cemeteryOpenCD"] ~= nil then
	    		local v1 = tonumber(CEMETERY_INFO["CD"]["cemeteryOpenCD"])
		        if v1 > 0 then
		            CEMETERY_INFO["CD"]["cemeteryOpenCD"] = v1 * 0.001
		        end 
	       	end
	       	if CEMETERY_INFO["CD"]["cemeteryCloseCD"] ~= nil then
	    		local v1 = tonumber(CEMETERY_INFO["CD"]["cemeteryCloseCD"])
		        if v1 > 0 then
		            CEMETERY_INFO["CD"]["cemeteryCloseCD"] = v1 * 0.001
		        end 
	       	end
	       	if CEMETERY_INFO["CD"]["deadReviveCD"] ~= nil then
	       		local v1 = tonumber(CEMETERY_INFO["CD"]["deadReviveCD"])
		        if v1 > 0 then
		            CEMETERY_INFO["CD"]["deadReviveCD"] = v1 * 0.001
		        end
	       	end
	       	if CEMETERY_INFO["CD"]["nextBlessTime"] ~= nil then
	    		local v1 = tonumber(CEMETERY_INFO["CD"]["nextBlessTime"])
		        if v1 > 0 then
		            CEMETERY_INFO["CD"]["nextBlessTime"] = v1 * 0.001
		        end 
	       	end
	    end
    end
    if params["canReviveQuick"] ~= nil then
    	CEMETERY_INFO["canReviveQuick"] = params["canReviveQuick"]
    else
    	CEMETERY_INFO["canReviveQuick"] = nil
    end
end
-- function backCemeteryCMD(cmdname,params)
-- 	-- body
-- 	if cmdname == "cemetery.get.info" then
--     	praseCemetery(params)
--     elseif cmdname == "cemetery.bless" then
--     	praseCemetery(params)
--     elseif cmdname == "cemetery.player.contribution" then
--     	praseCemetery(params)
--     elseif cmdname == "cemetery.player.click.revive" then
--     	praseCemetery(params)
--     end
-- end
function isInRevive()
	MyPrint("isInRevive()")
	if CEMETERY_INFO == nil then
		MyPrint("isInRevive___no data1")
		return 0 -- no data
	end
    if CEMETERY_INFO["KINGDOM"] == nil then
    	MyPrint("isInRevive___no data2")
    	return 0 -- no data
    end
    if CEMETERY_INFO["ACT"] == nil then
    	MyPrint("isInRevive___no data3")
    	return 0 -- no data
    end

	MyPrint("isInRevive()__1")
    local endT = tonumber(CEMETERY_INFO["ACT"]["et"])
    local nT = tonumber(GlobalData:comFunc("getTimeStamp",0):getCString())
    -- local nT = GlobalData:shared():getTimeStamp()
    if endT==nil then
    	return 0
    end
    if endT <= nT then
    	MyPrint("isInRevive___nt [ " .. nT .. " ]" .. " eT [ " .. endT .. " ]")
    	return 0 -- no data
    end

	MyPrint("isInRevive()__1")
	local cemeterystat = tonumber(CEMETERY_INFO["KINGDOM"]["cemeterystat"])
	MyPrint("isInRevive()__1")
	local revivestat = tonumber(CEMETERY_INFO["KINGDOM"]["revivestat"])
	MyPrint("isInRevive()__1")
	if cemeterystat == 0 then  -- [等待国王开启复活活动]
		if revivestat == 0 then
			MyPrint("isInRevive___state[ to be open ]")
			return 1
		end
	elseif cemeterystat == 1 then-- 墓地活动开启
    	local pnv = 0
    	if nil ~= CEMETERY_INFO["PLAYER"] then
            pnv = tonumber(CEMETERY_INFO["PLAYER"]["needcontributionvalue"])
        end
        if revivestat ~= 0 then -- [捐赠/等待国王复活王国兵/王国兵复活]
            if pnv > 0 then  -- 自己有死兵
            	MyPrint("isInRevive___state[ open and has dead ]")
            	return 2 
            else     --  自己无死兵
            	MyPrint("isInRevive___state[ open and no dead ]")
            	return 2   
            end
        end
    end
    MyPrint("isInRevive___no data4")
    return 0
end

function createReviveCity(cinfo, arr)
	MyPrint("createReviveCity____1")

	if nil == cinfo then return false end

	-- 开关
	local dict0 = CCDictionary:create()
    dict0:setObject(CCString:create("graveyard"), "1")
    if CCCommonUtilsForLua:comFunc("isFunOpenByKey", dict0):getValue() == false then
        return false
    end

	if cinfo:getProperty("parentCityIndex") ~= cinfo:getProperty("cityIndex") then
		return false
	end

	local cityIndex = cinfo:getProperty("cityIndex")

	-- dict0:setObject(CCString:create("39"), "1")
	-- local node = TemporaryViewNoticController:comFunc("WorldMapView:getCityLuaNodeByName",dict0)
	-- if node == nil then
	-- 	return false
	-- end

	local bnode = WorldMapView:comFunc("getCityBatchNode", 0)
	if bnode == nil then
		return false
	end

	local retDic = cinfo:comFunc("GetPositionInMap", 0)
	if nil == retDic then
		return false
	end

	local retTable = dictToLuaTable(retDic)
	local x = retTable["x"]
	local y = retTable["y"]
	MyPrint("retTable x : " .. tostring(x))
	MyPrint("retTable y : " .. tostring(y))
	if x == nil or y == nil then
		return false
	end

	local node = cc.Node:create()
	node:setLocalZOrder(cityIndex)
	node:setPosition(x, y)
	node:setScale(0.8)
	bnode:addChild(node)
	arr:addObject(node)

	local path = cc.FileUtils:getInstance():getWritablePath() .. "lua"
	loadLuaResource(path .. "/revive/resources/revive_world.plist")
	MyPrint("createReviveCity____2")
	MyPrint("createReviveCity____7")
	
	-- create city
	local isInView = false
	local isInSelf = GlobalData:comFunc("getPlayerInfo",0):comFunc("isInSelfServer",0):getValue()
    if isInSelf == true then
		if CEMETERY_INFO ~= nil then
	        if CEMETERY_INFO["KINGDOM"] ~= nil then
			    local cemeterystat = tonumber(CEMETERY_INFO["KINGDOM"]["cemeterystat"])
			    if cemeterystat == 1 then
			        isInView = true
			        local userHasDead = false
			        if nil ~= CEMETERY_INFO["PLAYER"] then
			            local nv = tonumber(CEMETERY_INFO["PLAYER"]["needcontributionvalue"])
			            if nv > 0 then
			                userHasDead = true
			            end
			        end
			        local revivestat = tonumber(CEMETERY_INFO["KINGDOM"]["revivestat"])
			        if revivestat == 0 then
			            if userHasDead == false then
			                isInView = false
			            end
			        elseif revivestat == 3 then
			            if userHasDead == false then
			                isInView = false
			            end
			        end
			    end
			end
	    end
	end
	local dic1 = CCDictionary:create()
	dic1:setObject(CCString:create(tostring("revive3.png")), "1")
	local spr2 = CCLoadSprite:comFunc("createSprite", dic1)
	-- local spr2 = CCLoadSprite:createSprite("revive3.png")
	node:addChild(spr2)
	spr2:setPosition(0, 64)
	-- spr2:setLocalZOrder(cityIndex)
	-- arr:addObject(spr2)
	if isInView == true then
		-- local spr1 = CCLoadSprite:createSprite("revive2.png")
		dic1:setObject(CCString:create(tostring("revive2.png")), "1")
		local spr1 = CCLoadSprite:comFunc("createSprite", dic1)
		node:addChild(spr1)
		spr1:setPosition(15, 206)
		-- spr1:setLocalZOrder(cityIndex)
		-- arr:addObject(spr1)
	else
		-- local spr1 = CCLoadSprite:createSprite("revive4.png")
		dic1:setObject(CCString:create("revive4.png"), "1")
		local spr1 = CCLoadSprite:comFunc("createSprite", dic1)
		node:addChild(spr1)
		spr1:setPosition(15, 206)
		-- spr1:setLocalZOrder(cityIndex)
		-- arr:addObject(spr1)
	end
	
	-- local spr0 = CCLoadSprite:createSprite("revive1.png")
	dic1:setObject(CCString:create(tostring("revive1.png")), "1")
	local spr0 = CCLoadSprite:comFunc("createSprite", dic1)
	node:addChild(spr0)
	spr0:setPosition(15,310)
	-- spr0:setLocalZOrder(cityIndex)
	-- under:setScale(0.8)
	-- arr:addObject(spr0)
	if WORLDCITY == nil then
		WORLDCITY={}
	end
	if WORLDCITY["revive"] == nil then
		require("game.revive2.ReviveCommandPlus")
		local  dict = CCDictionary:create()
		local cmd = ReviveGetInfoCmd.create()
		cmd:send()
		-- dict:setObject(CCString:create(tostring("cemetery.get.info")),"1")
		-- LuaController:comFunc("sendCMD",dict)
		-- LuaController:getInstance():sendCMD("cemetery.get.info")
		WORLDCITY["revive"]={}
		WORLDCITY["revive"][1] = path
		WORLDCITY["revive"][2] = "/revive/resources/"
		WORLDCITY["revive"][3] = "Revive2World"
	end
	MyPrint("createReviveCity____10")

    if isInView == true then
    	local parPath = path .. "/revive/particles/"
    	local dict = CCDictionary:create()

		dict:setObject(CCString:create(tostring(parPath .. "Towerflare")),"1")
		local particle1 = LuaController:comFunc("createParticleInPoolForLua",dict)
    	-- local particle1 = LuaController:createParticleInPoolForLua(parPath .. "Towerflare")
		if particle1 ~= nil then
			particle1:setPosition(x+15,y+200)
			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle1,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle1,tag)
			arr:addObject(particle1)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Spring_z")),"1")
		local particle2 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle2 = LuaController:createParticleInPoolForLua(parPath .. "Spring_z")
		if particle2 ~= nil then
			particle2:setPosition(x-10,y+180)

			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle2,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle2,tag)
			arr:addObject(particle2)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Spring_y")),"1")
		local particle3 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle3 = LuaController:createParticleInPoolForLua(parPath .. "Spring_y")
		if particle3 ~= nil then
			particle3:setPosition(x+35,y+180)

			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle3,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle3,tag)
			arr:addObject(particle3)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Waterflare_1")),"1")
		local particle4 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle4 = LuaController:createParticleInPoolForLua(parPath .. "Waterflare_1")
		if particle4 ~= nil then
			particle4:setPosition(x-20,y+120)

			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle4,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle4,tag)
			arr:addObject(particle4)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Waterflare_4")),"1")
		local particle5 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle5 = LuaController:createParticleInPoolForLua(parPath .. "Waterflare_4")
		if particle5 ~= nil then
			particle5:setPosition(x+16,y+120)
			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle5,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle5,tag)
			arr:addObject(particle5)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Waterflare_1")),"1")
		local particle6 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle6 = LuaController:createParticleInPoolForLua(parPath .. "Waterflare_1")
		if particle6 ~= nil then
			particle6:setPosition(x+40,y+120)
			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle6,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle6,tag)
			arr:addObject(particle6)
		end

		dict:setObject(CCString:create(tostring(parPath .. "Waterflare_3")),"1")
		local particle7 = LuaController:comFunc("createParticleInPoolForLua",dict)
		-- local particle7 = LuaController:createParticleInPoolForLua(parPath .. "Waterflare_3")
		if particle7 ~= nil then
			particle7:setPosition(x+25,y+30)
			dict:setObject(CCInteger:create(200),"1")
			dict:setObject(CCString:create(tostring(cinfo:getProperty("cityIndex") .."")),"2")
			local tag = TemporaryViewNoticController:comFunc("WorldMapView:getBatchTagForLua",dict)
			-- local tag = worldmap:getBatchTagForLua(200,cinfo:getProperty("cityIndex"))
			dict:setObject(particle7,"1")
			dict:setObject(tag,"2")
			TemporaryViewNoticController:comFunc("WorldMapView:addParticleToBatch",dict)
			-- worldmap:addParticleToBatch(particle7,tag)
			arr:addObject(particle7)
		end
	end
	return true
end