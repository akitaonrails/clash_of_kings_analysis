local IFFindResTileCmd = class("IFFindResTileCmd", LuaCommandBase)

function IFFindResTileCmd.create(resType, level, item, noRecord, findKey,levels)
	local ret = IFFindResTileCmd.new()
	ret:initWithName("res.tile.find")
	ret:putParam("type", CCInteger:create(resType))
	if level then
		ret:putParam("level", CCInteger:create(tonumber(level)))
	end
	if levels and levels ~= "" then
		ret:putParam("levels", CCString:create(tostring(levels)))
	end
	if item and item ~= "" then 
		ret:putParam("item", CCString:create(item))
	end
	if noRecord ~= nil then
		local noRecord = noRecord or 0
		ret:putParam("NoRecord", CCInteger:create(noRecord))
	end
	ret.findKey = findKey
  	return ret
end

function IFFindResTileCmd:handleReceive( dict )
	MyPrint("IFFindResTileCmd:handleReceive")
	local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "res.tile.find" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
	end
	
	if params:objectForKey("errorCode") ~= nil then
		local errorCode = params:valueForKey("errorCode"):getCString()
		MyPrint("IFFindResTileCmd:handleReceive ... errorCode .. " .. errorCode)
		CCCommonUtilsForLua:call("flyHint", "", "", getLang(errorCode))
		return true
	end

	local dict = tolua.cast(params, "CCDictionary")
	local t = dictToLuaTable(dict)
	-- dump(t, "IFFindResTileCmd:onAssociateRecieve")

	if dict then
		if t.type == 7 then -- 
			CCUserDefault:sharedUserDefault():setIntegerForKey("save_search_level", tonumber(t.level))
		end
		local x = tonumber(t.x)
		local y = tonumber(t.y)
			--【Awen】当没有搜到结果时，清空引导
			local function clearGuide()
				
			end

			if not x or not y then
				-- 113228=今日剩余使用次数不足，激活VIP可以无限制的使用此功能
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("113228"))
				clearGuide()
			elseif x == -1 or y == -1 then
				-- 113229=现在世界上没有您想寻找的资源点或者怪物
				CCCommonUtilsForLua:call("flyHint", "", "", getLang("113229"))
    			CCSafeNotificationCenter:postNotification(MSG_FIND_NO_RESULT)
				clearGuide()
			else
				local worldmap = WorldMapView:call("instance")
				if worldmap and SceneController:call("getCurrentSceneId") == 11 then
					local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    				local serverId = playerInfo:getProperty("currentServerId")
					
					if self.findKey == nil or self.findKey == "monsterAttack" then
						local resSearchCount = WorldController:call("getInstance"):getProperty("resSearchCount")
						resSearchCount = resSearchCount+1
						WorldController:call("getInstance"):setProperty("resSearchCount", resSearchCount)
					end
					local Ptidx = WorldController:call("getIndexByPoint", ccp(x,y))
					local scene = cc.Director:sharedDirector():getRunningScene()
					runTimeDelayFunc(scene, function ()
						worldmap:call("gotoTilePoint", ccp(x,y), true,serverId)
						runTimeDelayFunc(scene, function ()
							worldmap:call("openTilePanel", Ptidx)
						end, 0.3)

					end, 0.5)
					--【Awen】记录索引 
					cc.UserDefault:getInstance():setIntegerForKey("FindResResultIndex", Ptidx);
					cc.UserDefault:getInstance():flush();
				else
					local Ptidx = WorldController:call("getIndexByPoint", ccp(x,y))
					SceneController:call("gotoScene", 11, false, true, Ptidx)
					PopupViewController:call("forceClearAll", true)
				end
				if self.findKey == nil then
					CCSafeNotificationCenter:postNotification("showFindResoultTip",params)
				end
			end
		-- end
	end
    return true
end

return IFFindResTileCmd