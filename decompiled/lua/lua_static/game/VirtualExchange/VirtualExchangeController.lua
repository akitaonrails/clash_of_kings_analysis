local VirtualExchangeController = class("VirtualExchangeController")

function VirtualExchangeController:ctor(groupKey)
	self.m_groupKey = groupKey
end

function VirtualExchangeController:checkLibaoFile(fileName,md5, curLanguage)
	local oldLiBaoFileName = "LiBao_war_resource_z2,LiBao_baoxiangwangzi,LiBao_emergency_z1,LiBao_research_stone_z2,LiBao_build_speedup_max_z3,"
	local md5s = string.split(md5,"|") or {}
	if #md5s >= 2 then
		for k,v in pairs(md5s) do
			local vec = string.split(v,";")
			local language = vec[1]
			if string.find(language,curLanguage) or language == curLanguage then
				md5 = vec[2]
				fileName = fileName.."_"..language
				break
			end
		end
	else
		local defaultMD5 = string.split(md5s[1],";")
		if #defaultMD5 >= 2 then
			fileName = fileName.."_default"
			md5 = defaultMD5[2]
		end
	end
	--新资源安卓压缩包
	if not string.find(oldLiBaoFileName, fileName) then
		if isAndroid() then
			fileName = fileName.."_a"
		end
	end
	-- dump(fileName,"hxqqqq fileName is")
	-- dump(md5,"hxqqqq md5 iiiiii is")
	if LiBaoController:getInstance():call("checkGiftFilesOk", fileName,md5,"3") == false then
		LuaController:call("luaUpdateNewResource", fileName, md5, 3)
	end
end

-- 取所有可用礼包
function VirtualExchangeController:getAllGiftAndCheckDown()
	local xmlData = CCCommonUtilsForLua:getGroupByKey(self.m_groupKey)

	local curLanguage = LocalController:call("getLanguageFileName")
	if curLanguage == "zh_CN" then
        curLanguage = "CN"
    elseif curLanguage == "zh_TW" then
        curLanguage = "TW"
    else
        curLanguage = string.upper(curLanguage)
	end
	-- dump(curLanguage,"hxq curLanguage is")
	local beShowData = {}
	local rewardIds = {}
	for k,v in pairs(xmlData or {}) do
		local _fileName = ""
		local _md5 = ""
		_fileName = v.picture
		local oldFileName = v.picture	
        if isIOS() then
			_md5 = v.md5
		else
			_md5 = v.androidmd5			
		end		

		if _fileName and _fileName ~= "" and _md5 and _md5 ~= "" then
			self:checkLibaoFile(_fileName,_md5, curLanguage)
		end
		beShowData[#beShowData + 1] = v
		rewardIds[#rewardIds + 1] = v.reward
		local rwd = GlobalData:call("getCachedRewardData", v.reward)
        local rwdData = arrayToLuaTable(rwd)
        if #rwdData == 0 then 
            table.insert(rewardIds, v.reward)
        else
            v.rewardData = rwdData
        end
    end
    dump(rewardIds, "rewardIds is: ")
    if #rewardIds > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardIds)
    end

    self.m_showLibao = beShowData
    return self.m_showLibao
end

function VirtualExchangeController.setImageShow(info, sprImage)
	if not sprImage then
		return
	end
	local popImg = info.picture
    dump(popImg,"hxq popImg is")
    -- 背景图
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    local curLanguage = LocalController:call("getLanguageFileName")
    if curLanguage == "zh_CN" then
        curLanguage = "CN"
    elseif curLanguage == "zh_TW" then
        curLanguage = "TW"
    else
        curLanguage = string.upper(curLanguage)
    end

    local frame
    if curLanguage then
        local cfg_file = rootPath .. "/resources/"..popImg.."_localize.lua"
        local localizeList = nil
        if cc.FileUtils:getInstance():isFileExist(cfg_file) then    
            localizeList = require("resources/"..popImg.."_localize.lua")
        end
        if localizeList then
            if localizeList[curLanguage] then
                loadLuaResource(rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
            end
        else
            loadLuaResource(rootPath .. "/resources/"..popImg.."_localize.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
            if frame == nil then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
            end
        end
    end
    --IOS
    if isIOS() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(rootPath .. "/resources/"..popImg.."_"..curLanguage..".plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(rootPath .. "/resources/"..popImg.."_default.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_view_v4.png");
            end
        end
    end

    --Android
    if isAndroid() then
        if not frame then
            --LiBao_wenmingjiejing_CN_view_v4
            loadLuaResource(rootPath .. "/resources/"..popImg.."_"..curLanguage.."_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_a_view_v4.png");
            end
        end
        if not frame then
            loadLuaResource(rootPath .. "/resources/"..popImg.."_default_a.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.jpg");
            if nil == frame then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_default_a_view_v4.png");
            end
        end
    end

    if not frame then
        loadLuaResource(rootPath .. "/resources/"..popImg.."_localize.plist")
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
        if nil == frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
        end
    end

    if not frame then
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
    end

    if not frame then
        -- 再为空取默认图片
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
    end

    sprImage:setSpriteFrame(frame)
end

return VirtualExchangeController