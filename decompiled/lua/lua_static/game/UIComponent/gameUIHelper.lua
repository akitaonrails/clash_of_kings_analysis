--游戏主UI资源配置解析类
local GameUIHelper = class("GameUIHelper")
local xmlName = "game_ui_skin" --前台表名

--根据配表获取当前UI配置信息
function GameUIHelper:getGameUIConfig(dict)
    if nil == dict then
        return
    end
    local now = getTimeStamp()	
	local XMLData = CCCommonUtilsForLua:getGroupByKey(xmlName)
	local _skinId --获取符合条件的uiID     
    local _fromCountry = GlobalData:call("shared"):getProperty("fromCountry")	
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")	
    local _regCountry = playerInfo:call("getRegCountry")
--------------------------------------local fun----------------------------------
    --检查数据
	local function checkLegal(skinId)		
		local startTime = CCCommonUtilsForLua:call("UTCDataToTimeStamp", XMLData[skinId].startTime)
		local endTime = CCCommonUtilsForLua:call("UTCDataToTimeStamp", XMLData[skinId].endTime)
		--时间判断
		if now < startTime or now > endTime then
			-- dump("hxq get_UicommonentName time false")
			return false
		end	
		--国家
		local country = XMLData[skinId].country         
		if not(country == "ALL"  or string.find(country, _fromCountry) or string.find(country,_regCountry)) then
			-- dump("hxq get_UicommonentName country false")
			return false
		end		
		--开关
		if not CCCommonUtilsForLua:isFunOpenByKey(XMLData[skinId].functionOn) then
			-- dump("hxq get_UicommonentName functionOn false")
			return false
		end
		--资源        
        local md5 = isAndroid() and XMLData[skinId].androidmd5 or XMLData[skinId].iosmd5		
        DynamicResourceController2:call("initFunPackResource", XMLData[skinId].resourceName, md5, 1, 1)
		if not DynamicResourceController2:call("checkDynamicResource", XMLData[skinId].resourceName) then			
			-- dump(XMLData[skinId].resourceName,"hxq get_UicommonentName resourceName false")
			return false
		end
		--检查通过
		return true
    end

    --解析配表
	local function parseXML()	
		for _, info in pairs(XMLData or {}) do
			if checkLegal(info.id) then
				_skinId = info.id
				break
			end
		end
	end	
--------------------------------------local fun----------------------------------    	
    parseXML()
	CCLoadSprite:call("doResourceByCommonIndex", 666, true)
    --检查到合法项
	if _skinId then
		dict:setObject(CCString:create(XMLData[_skinId].ccbiName), "ccbiName")
		dict:setObject(CCString:create(XMLData[_skinId].IPXHeadName), "IPXHeadName")
		dict:setObject(CCString:create(XMLData[_skinId].resourceName), "dynResName")
		dict:setObject(CCString:create(XMLData[_skinId].id),"skinId")
		dict:setObject(CCString:create(XMLData[_skinId].dyRes or ""),"dyRes")
		return
    --走默认配置
    else
		dict:setObject(CCString:create("gameUI"), "ccbiName")
		dict:setObject(CCString:create("IPX_mainHead.png"), "IPXHeadName") 
		return
    end
end

--@description: gameUI上添加特效
--@param : dict(gameUI配置id,特效节点Node)
--@return: nil
function GameUIHelper:addUIParticle(dict)
    if nil == dict then
        return
    end
	local skinId = dict:valueForKey("skinId"):getCString()
	local particleNode = dict:objectForKey("particleNode")
	if skinId == "" or nil == particleNode then
		dump("GameUIHelper:addUIParticle return nil")
		return
	end
	particleNode:removeAllChildren()

	local particleInfo = CCCommonUtilsForLua:getPropByIdGroup(xmlName,skinId, "particle")
	if particleInfo == "" then
		return
	end
	for k, v in pairs(string.split(particleInfo,"|")) do
		local temp = string.split(v,";")
		if #temp == 3 then
			local params = {}
			params.parNode = particleNode
			params.isClearBeforeAdd = false
			params.tblParticles = {temp[1]..".plist"}
			params.tblPositions= {cc.p(atoi(temp[2]),atoi(temp[3]))}
			createParticlesNode(params)
		end
	end
end

return GameUIHelper