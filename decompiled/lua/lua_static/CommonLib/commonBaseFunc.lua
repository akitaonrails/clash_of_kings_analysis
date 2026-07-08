local isNewLua = true
local cc = cc
local Dprint = Dprint
local Drequire = Drequire
local CCBReaderLoad = CCBReaderLoad

local __cached_group_data__ = {}

-- 如果是float型，需要转成float， 即类型”@float5.5"
callItSelfCallFunc = function(self, funcName, ...)
	local args = {... }
	local dict = 0
	if #args > 0 then
		dict = CCDictionary:create()
		for key, param in pairs(args) do
			if type(param) == "number" then
				dict:setObject(CCInteger:create(param), tostring(key))
			elseif type(param) == "string" then
				if "@float" == string.sub(param, 1, 6) then
					param = string.sub(param, 7, string.len(param)-6)
					dict:setObject(CCFloat:create(tonumber(param)), tostring(key))
				else
					dict:setObject(CCString:create(param), tostring(key))
				end
			elseif type(param) == "boolean" then
				dict:setObject(CCBool:create(param), tostring(key))
			elseif type(param) == "userdata" then
				dict:setObject(param, tostring(key))
			elseif type(param) == "function" then
				dict:setObject(cc.CallFunc:create(param), tostring("key"))
			end
		end
	end

	local result = self:comFunc(funcName, dict)
	local resultType = type(result)
	if result == nil then
		return nil
	elseif result["getCString"] then
		return result:getCString()
	elseif result["getValue"] then
		return result:getValue()
	else
		return result
	end
end

--是否在跨服中
function isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end

--是否在pve服中
function isInPve2023ServerNow()
    local serverType = PlayerInfoController:getServerType()
    return serverType == ServerType.SERVER_PVE2023 or serverType == ServerType.SERVER_PVE2023_TEST
end

--是否屏蔽分享按钮
function isShieldShareBtn()
    if isHarmonyOS() then return true end
    if GlobalData:call("shared"):getProperty("analyticID") == "cn_honor" or GlobalData:call("shared"):getProperty("analyticID") == "cn_huawei" then
        return true 
    end
    return false
end
-- function getLang(strId, str1, str2, str3)
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create(strId), "1")
    -- local strTbl = {str1, str2, str3}
    -- local num = 0
    -- for i = 1, 3 do
    -- 	if strTbl[i] then
    -- 		num = num + 1
    -- 		dict:setObject(CCString:create(strTbl[i]), tostring(i + 1))
    -- 	else
    -- 		break
    -- 	end
    -- end
    -- local funcName = "getLang"
    -- if num > 0 then
    -- 	funcName = "getLang"..num
    -- end
    -- local pStr = LuaController:comFunc(funcName, dict):getCString()
    -- return pStr
function getLang(strId, ...)
    local nums = arg.n
    if nums == 0 then
        return LuaController:call("getLang", tostring(strId))    
    elseif nums == 1 then
        return LuaController:call("getLang1", tostring(strId), tostring(arg[1]))
    elseif nums == 2 then
        return LuaController:call("getLang2", tostring(strId), tostring(arg[1]), tostring(arg[2]))
    elseif nums == 3 then
        return LuaController:call("getLang3", tostring(strId), tostring(arg[1]), tostring(arg[2]), tostring(arg[3]))
    elseif nums == 4 then
        return LuaController:call("getLang4", tostring(strId), tostring(arg[1]), tostring(arg[2]), tostring(arg[3]), tostring(arg[4]))        
    elseif nums == 5 then
        return LuaController:call("getLang5", tostring(strId), tostring(arg[1]), tostring(arg[2]), tostring(arg[3]), tostring(arg[4]), tostring(arg[5]))
    else
        return LuaController:call("getLangX", tostring(strId), arg)
    end
end

--不定参数多语言替换 
function getLang4Lua(strId, ...)
    local originDialog = LuaController:call("getLang", tostring(strId))  
    for index, param in ipairs({...}) do
        originDialog = string.gsub(originDialog, "{" .. index - 1 .. "}", param)
    end 
    return originDialog
end

function _lang( strId )
    return LuaController:call("getLang", strId)
end

function _lang_1( strId, str1 )
    return LuaController:call("getLang1", strId, str1)
end

function _lang_2( strId, str1, str2 )
    return LuaController:call("getLang2", strId, str1, str2)
end

function _lang_3( strId, str1, str2, str3 )
    return LuaController:call("getLang3", strId, str1, str2, str3)
end

function _lang_4( strId, str1, str2, str3, str4 )
    return LuaController:call("getLang4", strId, str1, str2, str3, str4)
end

function getLangWithTable(strId, table)
    if table == nil or type(table) ~= "table" then
        return ""
    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create(strId), "1")
    local strTbl = table
    local max = #table
    max = math.min(max, 5)
    MyPrint("getLangWithTable max is "..tostring(max))
    for i = 1, max do
        if strTbl[i] then
            dict:setObject(CCString:create(strTbl[i]), tostring(i + 1))
        else
            break
        end
    end
    local funcName = "getLang"
    if max > 0 then
        funcName = "getLang"..max
    end
    local pStr = LuaController:comFunc(funcName, dict):getCString()
    return pStr
end

function getRewardType(itemId)
    itemId = tostring(itemId)

    if CCCommonUtilsForLua:isGoods(itemId) then
        return RewardTypeConfig.R_GOODS
    elseif CCCommonUtilsForLua:isEquip(itemId) then
        return RewardTypeConfig.R_EQUIP
    elseif CCCommonUtilsForLua:isDragonSkill(itemId) then
        return RewardTypeConfig.R_DRAGON_SKILL_ID
    elseif CCCommonUtilsForLua:call("isPropIdInGroup", "gem", itemId) then
        return RewardTypeConfig.R_EQUIPMENT_GEM
    elseif CCCommonUtilsForLua:call("isPropIdInGroup", "arkham_res", itemId) then
        return RewardTypeConfig.R_ARKHAM_RESOURCE
    elseif CCCommonUtilsForLua:isOutlandGoods(itemId) then
        return RewardTypeConfig.R_OUTLAND_ITEM
    end

    return RewardTypeConfig.R_GOODS
end

function setGoodsIcon(node, goodsId, size)
    if node then
        node:removeAllChildren()

        local iconName = CCCommonUtilsForLua:call("getPropByIdGroup","goods",goodsId,"icon")
        if string.isNilOrEmpty(iconName) == false then
            local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", iconName))
            CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, size, true)
            node:addChild(iconSpr)

            local combine_icon = CCCommonUtilsForLua:call("getPropByIdGroup","goods",goodsId,"combine_icon")
            if string.isNilOrEmpty(combine_icon) == false then
                local combineConfig = string.split(combine_icon, ",")
                if combineConfig[1] then
                    local spr = CCLoadSprite:createSprite(string.format("%s.png", combineConfig[1]))
                    if combineConfig[2] then
                        spr:setPositionX(atoi(combineConfig[2]))
                    end
                    if combineConfig[3] then
                        spr:setPositionX(atoi(combineConfig[3]))
                    end
                    CCCommonUtilsForLua:call('setSpriteMaxSize', spr, size, true)
                    if combineConfig[4] then
                        local scale = spr:getScale()
                        spr:setScale(atoi(combineConfig[4]) * scale)
                    end
                    node:addChild(spr)
                end
            end
        end
    end
end

-- 获取预设编队个数
function GgetFormationCount()
    local formationCount = 0
    local LvLimit = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","form_into_columns","k1"))
    local baseNum = atoi(CCCommonUtilsForLua:getPropByIdGroup("data_config","form_into_columns","k2"))
    LvLimit = LvLimit == 0 and 15 or LvLimit
    baseNum = baseNum == 0 and 2 or baseNum
    if FunBuildController:call("getMainCityLv") >= LvLimit then
        formationCount = formationCount + baseNum
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local svipLv = playerInfo:getProperty("SVIPLevel")
    if VipUtil:call("isSVIP") and svipLv > 0 and playerInfo:getProperty("vipEndTime") > GlobalData:call("shared"):call("getWorldTime") then
        local itemID = 7010 + svipLv-1
        local value = tonumber(CCCommonUtilsForLua:getPropById(tostring(itemID), "troop"))
        if value > 0 then
            formationCount = formationCount + value
        end
    end

    local columns_switch_34 = CCCommonUtilsForLua:isFunOpenByKey("columns_switch_34")
    local limit = columns_switch_34 and 10 or 5
    if formationCount > 5 then   -- 目前最多可以有10个编队 多余5个显示额外编队按钮
        if formationCount > limit then
            formationCount = limit
        end
    end
    --第6个预设编队
    local newNum = CCCommonUtilsForLua:call("getEffectValueByNum", EffectType.AddNewTroop)
    formationCount = formationCount+newNum
    return formationCount
end

-------------- 部分原函数调用方式还原 Start----------------
function CCLoadSprite:createSprite(sprPath, sprType)
    sprType = sprType or CCLoadSpriteType.CCLoadSpriteType_NONE
    return CCLoadSprite:call("createSprite", sprPath, sprType)
	-- local dic1 = CCDictionary:create()
	-- dic1:setObject(CCString:create(tostring(sprPath)), "1")
	-- local sprM = CCLoadSprite:comFunc("createSprite", dic1)
	-- return sprM
end

--MM: 同名快捷函数，简直不要太常用。
function CCLoadSprite:loadResource(str)
    return CCLoadSprite:call("loadResource", str)
end

--MM: 同名快捷函数，常用
function CCLoadSprite:doResourceByCommonIndex(commonIndex, isLoad, isUseCount) --void|int/bool/bool
    isUseCount = isUseCount ~= nil and isUseCount or false
    CCLoadSprite:call("doResourceByCommonIndex", commonIndex, isLoad, isUseCount)
end

--MM：同名快捷函数，但是并不是引用赋值，请获得返回值。
function CCCommonUtilsForLua:splitString(str, deli)
    return string.split(str, deli)
end

function CCCommonUtilsForLua:isIosAndroidPad()
    if self.m_isIosAndroidPad == nil then -- 没必要重复调C++
        self.m_isIosAndroidPad = CCCommonUtilsForLua:call("isIosAndroidPad")
    end
    return self.m_isIosAndroidPad
end

function CCCommonUtilsForLua:isPad()
    if self.m_isPad == nil then -- 没必要重复调C++
        self.m_isPad = CCCommonUtilsForLua:call("isPad")
    end
    return self.m_isPad
end

function CCCommonUtilsForLua:setButtonTitle(btn, title)
    CCCommonUtilsForLua:call("setButtonTitle", btn, title)
end

--messageParam和发送聊天消息时的参数表一致
function CCCommonUtilsForLua:notifChatClicMessageResult(messageParam,closeChat,alertText)
    CCCommonUtilsForLua:call("notifChatClicMessageResult",messageParam,closeChat,alertText)
end
--@desc:打开悬浮聊天
function CCCommonUtilsForLua:openSmallWindowChatView(teamId,rect)
    CCCommonUtilsForLua:call("openSmallWindowChatView",teamId,rect)
end
--@desc:关闭悬浮聊天
function CCCommonUtilsForLua:closeSmallWindowChatView()
    CCCommonUtilsForLua:call("closeSmallWindowChatView")
end

function PopupViewController:addPopupView(view, useAnimation, needLayout)
    if view == nil then
        MyPrint("view is nil")
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(view, "1")
    if useAnimation ~= nil then
    	dict:setObject(CCBool:create(useAnimation), "2")
    end
	if needLayout ~= nil then
		dict:setObject(CCBool:create(needLayout), "3")
	end
	PopupViewController:comFunc("addPopupView", dict)
end

function PopupViewController:addPopupInView(view, needLayout, useAnimation, openAnimation, isHD)
    if view == nil then
        MyPrint("view is nil")
        return
    end
    local dict = CCDictionary:create()
    dict:setObject(view, "1")
    if needLayout ~= nil then
    	dict:setObject(CCBool:create(needLayout), "2")
    end
	if useAnimation ~= nil then
		dict:setObject(CCBool:create(useAnimation), "3")
	end
	if openAnimation ~= nil then
		dict:setObject(CCBool:create(openAnimation), "4")
	end	
	if isHD ~= nil then
		dict:setObject(CCBool:create(isHD), "5")
	end

	PopupViewController:comFunc("addPopupInView", dict)
end

function LuaController:sendCMD(commandId, data)
	local dict = CCDictionary:create()
    dict:setObject(CCString:create(tostring(commandId)), "1")
    if data then
    	dict:setObject(data, "2")
    end
    LuaController:comFunc("sendCMD", dict)
end

function LuaController:getSECLang(lastTime)
	local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(tonumber(lastTime)),"1")
    local timeStr = LuaController:comFunc("getSECLang",dict):getCString()
    return timeStr
end

function LuaController:showFAQ(faqId)
    LuaController:call("showFAQ",faqId)
end

function LuaController:flyHint(icon, titleText, context, proY, isMid, time, dy)
	local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(icon)),"1")

    if titleText ~= nil then
    	dic1:setObject(CCString:create(titleText),"2")
    end
    if context ~= nil then
    	dic1:setObject(CCString:create(context),"3")
    end
    if proY ~= nil then
    	dic1:setObject(CCFloat:create(proY),"4")
    end
    if isMid ~= nil then
    	dic1:setObject(CCBool:create(isMid),"5")
    end
    if time ~= nil then
    	dic1:setObject(CCFloat:create(time),"6")
    end
    if dy ~= nil then
    	dic1:setObject(CCFloat:create(dy),"7")
    end
    LuaController:comFunc("flyHint", dic1)
    return dialog
end

function LuaController:addSkeletonAnimation(node, skeletonDataFile, atlasFile, aniName, scale)

	local dic1 = CCDictionary:create()
    dic1:setObject(node, "1")
    if skeletonDataFile ~= nil then
    	dic1:setObject(CCString:create(tostring(skeletonDataFile)), "2")
    end
    if atlasFile ~= nil then
    	dic1:setObject(CCString:create(tostring(atlasFile)), "3")
    end
    if aniName ~= nil then
    	dic1:setObject(CCString:create(tostring(aniName)), "4")
    end
    if scale ~= nil then
    	dic1:setObject(CCFloat:create(tonumber(scale)), "5")
    end
    LuaController:comFunc("addSkeletonAnimation", dic1)
end
 
function LuaController:createParticleForLua(parPath)
    ParticleController:call("createParticleForLua", parPath)
end

function LuaController:getImperialTouchLayer()
    return LuaController:comFunc("getImperialTouchLayer",0)
end

function CCCommonUtilsForLua:getPropById(propId, propParam)
    return CCCommonUtilsForLua:call("getPropById", propId, propParam)
end

function CCCommonUtilsForLua:getPropByIdGroup(group,propId, propParam)
    return CCCommonUtilsForLua:call("getPropByIdGroup",group, propId, propParam)
end

function CCCommonUtilsForLua:getPropDictByIdGroup(group,propId)
    local dict = CCCommonUtilsForLua:call("getPropDictByIdGroup",group, propId)
    local groupDict = dictToLuaTable(dict)
    return groupDict
end

local functionKeyList = {}
function functionOpenKeyInit()
    functionKeyList = {}
end

function isFunOpenByKey(key)
    if not UiCompoentControoller.checkHasInitData() then
        return CCCommonUtilsForLua:isFunOpenByKey(key)
    else
        if functionKeyList[key] == nil then
            functionKeyList[key] = CCCommonUtilsForLua:isFunOpenByKey(key)
        end
        return functionKeyList[key]
    end
end

-- loading之前取不到服务器下发开关，客户端xml存一份要用到的开关
local _client_func_data = nil
function isFunOnInClient(key)
    local ret = false
    if not _client_func_data then
        _client_func_data = {}
        local xmlData = CCCommonUtilsForLua:getGroupByKey('client_function')
        for i, v in pairs(xmlData) do
            _client_func_data[v.name] = v
        end
    end
    local info = _client_func_data[key]
    if not info then
        return false
    end
    --platform
    local targetPlatform = cc.Application:getInstance():getTargetPlatform()
    if targetPlatform == cc.PLATFORM_OS_IPHONE or targetPlatform == cc.PLATFORM_OS_IPAD then
        if info.ios == '1' then
            ret = true
        end
    elseif targetPlatform == cc.PLATFORM_OS_ANDROID then
        if info.android == '1' then
            ret = true
        end
    end
    --version
    local version = info.version or ''
    if version ~= '' and not CCCommonUtilsForLua:call("checkVersion", version) then
        ret = false
    end
    return ret
end

function initFunOnInClient()
    _client_func_data = nil
end

function CCCommonUtilsForLua:isFunOpenByKey(key)
    -- local dic1 = CCDictionary:create()
    -- dic1:setObject(CCString:create(tostring(key)), "1")
    -- return CCCommonUtilsForLua:comFunc("isFunOpenByKey", dic1):getValue()
    -- return CCCommonUtilsForLua:call("isFunOpenByKey", key)
    if not UiCompoentControoller.checkHasInitData() then
        return CCCommonUtilsForLua:call("isFunOpenByKey", key)
    else
        if functionKeyList[key] == nil then
            functionKeyList[key] = CCCommonUtilsForLua:call("isFunOpenByKey", key)
        end
        return functionKeyList[key]
    end
end

function CCCommonUtilsForLua:getGroupByKey(groupKey, cache_for_lua)
    local groupDict = __cached_group_data__[groupKey]
    if not groupDict then
        local dict = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", groupKey) --ccdict*
        groupDict = dictToLuaTable(dict)

        if cache_for_lua then
            __cached_group_data__[groupKey] = groupDict
            LocalController:call("shared"):call("DBXMLManager"):call("removeGroupByKey", groupKey)
        end
    end
    return groupDict
end

function CCCommonUtilsForLua:purge()
    __cached_group_data__ = {}
end

function CCCommonUtilsForLua:addItemIcon(node, itemId, nameLbl)
    local dic1 = CCDictionary:create()
    dic1:setObject(node, "1")
    dic1:setObject(CCString:create(itemId), "2")
    if nameLbl then
        dic1:setObject(nameLbl, "3")
    end
    LuaController:comFunc("addItemIcon", dic1)
end

function CCCommonUtilsForLua:createGoodsIcon(toolID, mParent, defSize, mNum, mName, mDes,op)
    local dict = CCDictionary:create()
    dict:setObject(CCInteger:create(tonumber(toolID)), "1")
    dict:setObject(mParent, "2")

    local pArr = CCArray:create()
    pArr:addObject(CCFloat:create(defSize.width))
    pArr:addObject(CCFloat:create(defSize.height))
    dict:setObject(pArr, "3")
    if mNum ~= nil then
        -- CCLabelIF
        dict:setObject(mNum, "4")
    end
    if mName ~= nil then 
        -- CCLabelIF
        dict:setObject(mName, "5")
    end

    if mDes ~= nil then 
        -- CCLabelIF
        dict:setObject(mDes, "6")
    end
    if op ~= nil then 
        -- Float
        dict:setObject(CCFloat:create(op), "7")
    end
    CCCommonUtilsForLua:comFunc("createGoodsIcon", dict)
end

function CCCommonUtilsForLua:setSpriteGray(sprite, gray)
    local dict = CCDictionary:create()
    dict:setObject(sprite, "1")
    dict:setObject(CCBool:create(gray), "2")
    CCCommonUtilsForLua:comFunc("setSpriteGray", dict)
end

function CCCommonUtilsForLua:setSpriteMaxSize(sprite, limitNum, isForce)
    CCCommonUtilsForLua:call("setSpriteMaxSize", sprite, limitNum, isForce)
end

function CCCommonUtilsForLua:isPropIdInGroup(groupName,xmlId)
    return CCCommonUtilsForLua:call("isPropIdInGroup", groupName, xmlId)
end

function CCCommonUtilsForLua:isEquip(itemId)
    return CCCommonUtilsForLua:call("isPropIdInGroup", "equipment", tostring(itemId))
end

function CCCommonUtilsForLua:isGoods(itemId)
    return CCCommonUtilsForLua:call("isPropIdInGroup", "goods", tostring(itemId))
end

function CCCommonUtilsForLua:isDragonSkill(itemId)
    return CCCommonUtilsForLua:call("isPropIdInGroup", "dragon_skill", tostring(itemId))
end

function CCCommonUtilsForLua:isOutlandGoods(itemId)
    local model = OLegendItemController:getInstance():getItemModle()
    local config = model:getItemConfig(itemId)
    local state = not table.isNilOrEmpty(config)
    return state
end

function CCCommonUtilsForLua:isVietnam()
    local langCode = CCCommonUtilsForLua:call("getLanguage")
    if langCode == "vi" or langCode == "vi_VN" then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        if not playerInfo then
            return true
        else
            local countryCode = playerInfo:call("getRegCountry")
            if countryCode == "VN" or countryCode == "vn" then
                return true
            end
        end
    end
    return false
end

--判断当前端是否是折扣端
local discountList = nil
function CCCommonUtilsForLua:isDiscountClient()
    if discountList == nil then
        local discountStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "discount_client_list", "k1")
        discountList = string.split(discountStr,";")
    end
    local analyticID = GlobalData:call("shared"):getProperty("analyticID")
    for k,v in pairs(discountList or {}) do
        if analyticID == v then
            return true
        end
    end
    return false
end

-- 检测是否在特殊地区
function CCCommonUtilsForLua:checkInSpecialRegion(countryName)
    return SpecialRegion[countryName] == true
end

-- 自己是否在特殊地区
function CCCommonUtilsForLua:checkSelfInSpecialRegion()
    local countryName = PlayerInfoController:getRegCountry()
    return CCCommonUtilsForLua:checkInSpecialRegion(countryName)
end

-- 大陆港澳台旗帜特殊处理 - 2020
function CCCommonUtilsForLua:changeFlagByRegCountryCOK(banner)  -- banner 被查看方旗帜
    if banner == "" then
        return ""
    end

    if CCCommonUtilsForLua:checkSelfInSpecialRegion() then  -- 查看方（自己）在特殊地区内
        if CCCommonUtilsForLua:checkInSpecialRegion(banner) then  -- 被查看方也在特殊地区
            return "COK"
        else
            return banner
        end
    else -- 查看方（自己）不在特殊地区
        if CCCommonUtilsForLua:checkInSpecialRegion(banner) then -- 被查看方在特殊地区
            return "CN"
        else
            return banner
        end
    end
end

-- 台湾名字特殊处理
function CCCommonUtilsForLua:changeRegionNameForTW(regionName)
    if regionName ~= "TW" then
        return regionName
    end

    local region = PlayerInfoController:getRegCountry()
    -- userBanner是后端根据ip判断的
    local userBanner = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("userBanner")
    local curLanguage = LocalController:call("getLanguageFileName")
    if (region == "TW" or userBanner == "TW") and curLanguage == "zh_TW" then
        return "TW" -- 台湾
    else
        return "151044" -- 151044=中國臺灣
    end
end

--获取文件名
function CCCommonUtilsForLua:getFileName(fileName)
    local pos = fileName:match(".+()%.%w+$")
    if pos then
        return fileName:sub(1, pos-1)
    else
        return fileName
    end
end

--获取领主半身像，默认返回spine格式
function CCCommonUtilsForLua:makeRolePortrait(pic,usePng)
    if string.isNilOrEmpty(pic) then
        return
    end
    local pNode = cc.Node:create()
    --创建静图
    local function createBustPng()
        CCLoadSprite:call("doResourceByGeneralIndex", 1, true)
        CCLoadSprite:call("doResourceByGeneralIndex", 2, true)
        CCLoadSprite:call("doResourceByGeneralIndex", 3, true)

        local name = pic.."_bust"
        local sprName = SpecialDynamicResController:call("getInstance"):call("getSpecialImage", name)
        local spriteBust = CCLoadSprite:createSprite(string.format("%s.png", sprName), CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON_BUST)
        if spriteBust then
            pNode:addChild(spriteBust)
        end
    end
    
    --创建spine
    local function createBustSpine()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local skin_file = table.concat({rootPath,"sk_face_",pic,"_bust.atlas"}) 
        local skin_json = table.concat({rootPath,pic,".json"})
        
        if cc.FileUtils:getInstance():isFileExist(skin_file) 
        and cc.FileUtils:getInstance():isFileExist(skin_json) then            
            local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
            if animationObj then
                animationObj:setPosition(0,-250)
                animationObj:setToSetupPose()
                animationObj:setAnimation(0, "dj", true)
                pNode:addChild(animationObj)                
            end
        else
            --没有spine先返回静图
            createBustPng()
        end
    end

    if usePng then
        createBustPng()
    else
        createBustSpine()        
    end
    return pNode
end

-- YesNoDialog Function List
-- dump(YesNoDialog, " YesNoDialog is -----------------")
if type(YesNoDialog) == "nil" then
	YesNoDialog = class("YesNoDialog")
end
function YesNoDialog:showTime(content, yesfunc, time, btnMsg, isBuild, sumTime, sumGold)
	local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(content)),"1")
    if yesfunc ~= nil then
    	dic1:setObject(cc.CallFunc:create(yesfunc),"2")
    end

    if time ~= nil then
    	dic1:setObject(CCInteger:create(tonumber(time)),"3")
    end

    if btnMsg ~= nil then
    	dic1:setObject(CCString:create(tostring(btnMsg)),"4")
    end

    if isBuild ~= nil then
    	dic1:setObject(CCBool:create(isBuild),"5")
    end

    if sumTime ~= nil then
    	dic1:setObject(CCInteger:create(tonumber(sumTime)),"6")
    end

    if sumGold ~= nil then
    	dic1:setObject(CCInteger:create(tonumber(sumGold)),"7")
    end

    local dialog = TemporaryViewNoticController:comFunc("YesNoDialog:showTime",dic1)
    return dialog
end

function YesNoDialog:show(content, yesfunc, gold, canShowMulti, nofunc, selfunc, buttonStr, iconName, showFAQ)
	local dic1 = CCDictionary:create()
    dic1:setObject(CCString:create(tostring(content)),"1")
    if yesfunc ~= nil then
    	dic1:setObject(cc.CallFunc:create(yesfunc),"2")
    end
    if gold ~= nil then
    	dic1:setObject(CCString:create(tostring(gold)),"3")
    end
    if canShowMulti ~= nil then
    	dic1:setObject(CCBool:create(canShowMulti),"4")
    end
    if nofunc ~= nil then
    	dic1:setObject(cc.CallFunc:create(nofunc),"5")
    end
    if selfunc ~= nil then
    	dic1:setObject(cc.CallFunc:create(selfunc),"6")
    end
    if buttonStr ~= nil then
    	dic1:setObject(CCString:create(tostring(buttonStr)),"7")
    end
    if iconName ~= nil then
    	dic1:setObject(CCString:create(tostring(iconName)),"8")
    end
    if showFAQ ~= nil then
    	dic1:setObject(CCBool:create(showFAQ),"9")
    end

    local dialog = TemporaryViewNoticController:comFunc("YesNoDialog:show",dic1)
    return dialog
end

function YesNoDialog:showCancelButton(dialog)
	local dic1 = CCDictionary:create()
    dic1:setObject(dialog, "1")
    TemporaryViewNoticController:comFunc("YesNoDialog:showCancelButton", dic1)
end

-- GlobalData Function List 失败
-- function GlobalData:getTimeStamp()
-- 	return GlobalData:comFunc("getTimeStamp",0):getCString()
-- end

-- CCSafeNotificationCenter
--[[
    注意:
    凡是 CCSafeNotificationCenter:registerScriptObserver 能做的
    utilityFunc.lua 里 registerScriptObserver 也能做到 且后则不要求self 是 cc.Ref *
    建议使用后者
]]
function CCSafeNotificationCenter:registerScriptObserver(self, handler, regKey)	
    local dic1 = CCDictionary:create()
    dic1:setObject(self, "1")
    dic1:setObject(CCInteger:create(tonumber(handler)), "2")
    dic1:setObject(CCString:create(tostring(regKey)), "3")
    CCSafeNotificationCenter:comFunc("registerScriptObserver", dic1)
end

function CCSafeNotificationCenter:unregisterScriptObserver(self, regKey)

    local dic1 = CCDictionary:create()
    dic1:setObject(self, "1")
    dic1:setObject(CCString:create(tostring(regKey)), "2")
    CCSafeNotificationCenter:comFunc("unregisterScriptObserver", dic1)
end

function CCSafeNotificationCenter:postNotification(regKey, objParam)
    CCSafeNotificationCenter:call("postNotification", regKey, objParam)
    -- local dic1 = CCDictionary:create()
    -- dic1:setObject(CCString:create(tostring(regKey)), "1")
    -- CCSafeNotificationCenter:comFunc("postNotification", dic1)
end


-- PopupBaseView baseFunc
function PopupBaseView:create(className)
	local instance =  PopupBaseView:call("create", 0)
    instance._BASE = "PopupBaseView"
    MyPrint("PopupBaseView xxxx",instance._BASE)
    return instance
end

--MM: luaInViewType:0的类型在view层面会默认有title，这是之前的不显示title bug的原因，不知道自己view的类型就不传这个值即可。
function PopupBaseView.init(self, isLua, luaInViewType)
	local dic0 = CCDictionary:create()
    dic0:setObject(CCBool:create(isLua == nil and true or isLua), "1")
    dic0:setObject(CCInteger:create(tonumber(luaInViewType == nil and 0 or luaInViewType)), "2")
    local initFinish = self:comFunc("init", dic0)
    return initFinish:getValue()
end
-- 失败，现在只能在init中调用(因为有的onEnter里面把它tolua.cast成CCNode的原因,不用tolua.cast就OK了)
function PopupBaseView.setTitleName(self, titleName)
    -- -- self:setTitleName(tostring(pStr))
    -- local dict = CCDictionary:create()
    -- dict:setObject(CCString:create(tostring(titleName)),"1")
    -- self:comFunc("setTitleName", dict)
    self:call("setTitleName", titleName)
end

--MM: 快捷方式！！
function PopupBaseView.setTouchEnabled(self, bool)
    -- local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    self:call("setTouchEnabled", true)
end

--MM: 快捷方式，C里本质上未实现这个功能，这里添加仅仅是为了容错。
function PopupBaseView.setTouchMode(self, mode)
    -- leave the code here ba.
    -- local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    -- touchNode:call("setTouchEnabled", true)
end

--MM: 同名快捷方式
function PopupBaseView.setIsHDPanel(self, flag)
    self:setHDPanelFlag(flag)
end

function PopupBaseView.setHDPanelFlag(self, flag)
	-- local dict = CCDictionary:create()
 --    dict:setObject(CCBool:create(flag),"1")
 --    self:comFunc("setHDPanelFlag", dict)
    self:call("setHDPanelFlag", flag)
end

function PopupBaseView.changeBGHeight(self, node)
    local dict = CCDictionary:create()
    dict:setObject(node,"1")
    self:comFunc("changeBGHeight",dict)
end

function PopupBaseView.getExtendHeight(self)
    return self:call("getExtendHeight")
end

function PopupBaseView.closeSelf(self)
    self:call("closeSelf")
end

function PopupBaseView.registerTouchFuncs(self)
    function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:call("setTouchEnabled", true)
    self:registerScriptTouchHandler(onTouch)
end

--这里的filePath目前在lua里都是全路径，是否要改装再议。
--注意1：已经将nodeccb addChilde到了viewSelf上，再次addChilde会报错！
--注意2：已经setContentSize，无需重复设置。
function CCBLoadFile(filePath, viewSelf, conSize)
    local proxy = cc.CCBProxy:create()
    local ccbiURL = filePath
    local vecTab = nil
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, viewSelf, vecTab, conSize)
    if nodeccb == nil then
        Dprint("loadccb error!! path=" .. filePath)
        return nil
    else
        Dprint("loadccb done~~ path=" .. filePath)
    end
    viewSelf.ccbNode = nodeccb
    viewSelf:addChild(nodeccb)
    viewSelf:setContentSize(nodeccb:getContentSize())
    return nodeccb
end

-- 打开特殊战报(不存放在个人邮件中,eg:联盟对决、皇家竞技场)
function openSpecialBattleReport(params, battleType, checkMail, createTime)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("openSpecialBattleReport"), "name")
    dict:setObject(CCString:create(battleType), "battleType") 
    dict:setObject(CCString:create(checkMail), "checkMail") 
    if createTime then
        dict:setObject(CCString:create(tostring(createTime)), "createTime") 
    end
    dict:setObject(params, "battleReport") 
    LuaController:call("openPopViewInLua", dict)
end
-------------- 部分原函数调用方式还原 End----------------
