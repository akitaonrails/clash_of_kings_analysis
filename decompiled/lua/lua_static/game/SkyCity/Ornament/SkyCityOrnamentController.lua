

local SkyCityOrnamentController = class("SkyCityOrnamentController")

SkyCityOrnamentControllerIns = SkyCityOrnamentControllerIns or nil
function SkyCityOrnamentController.getInstance()
	if  SkyCityOrnamentControllerIns == nil then
        SkyCityOrnamentControllerIns = SkyCityOrnamentController.new()
	end
	return SkyCityOrnamentControllerIns
end

function SkyCityOrnamentController:initConfigData(dict)
	Dprint("SkyCityOrnamentController:initConfigData+++")
	if not dict then 
        return 
	end
    -- 堆叠上限
    local decorationNum = dict:objectForKey("decoration_num")
    if decorationNum then 
		self.decorationStackMaxNum = decorationNum:intValue()
	end
    -- 最大分解
    local decomposeMax = dict:objectForKey("decompose_max")
    if decomposeMax then 
		self.decomposeMax = decomposeMax:intValue()
	end
end

function SkyCityOrnamentController:getOrnamentBgByQuality(quality)
    if tonumber(quality) == 2 then return "Common666_wupin_BG_lan.png" end
    if tonumber(quality) == 3 then return "Common666_wupin_BG_zi.png" end
    if tonumber(quality) == 4 then return "Common666_wupin_BG_cheng.png" end
    if tonumber(quality) == 5 then return "Common666_wupin_BG_jin.png" end
    return "Common666_wupin_BG_lv.png"
end

function SkyCityOrnamentController:getOrnamentNameByQuality(quality)
    if tonumber(quality) == 2 then return "672486" end
    if tonumber(quality) == 3 then return "672487" end
    if tonumber(quality) == 4 then return "119047" end
    if tonumber(quality) == 5 then return "672489" end
    return "672485"
end

function SkyCityOrnamentController:getOrnamentColorByQuality(quality)
    if tonumber(quality) == 2 then return cc.c3b(86, 166, 255) end
    if tonumber(quality) == 3 then return cc.c3b(205, 86, 255) end
    if tonumber(quality) == 4 then return cc.c3b(255, 158, 64) end
    if tonumber(quality) == 5 then return cc.c3b(255, 208, 64) end
    return cc.c3b(86, 255, 134)
end

function SkyCityOrnamentController:findConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_sky_city_decoration")
    return config[id]
end

function SkyCityOrnamentController:findLevelConfigByLevel(level)
    local config = luaXmlController:getGroupByKey("luaxml_sky_city_decoration_level")
    for _, v in pairs(config) do
        if tonumber(v.level) == tonumber(level) then 
            return v.honor
        end
    end
    return "-1"
end

function SkyCityOrnamentController:findLevelConfigDataByLevel(level)
    local config = luaXmlController:getGroupByKey("luaxml_sky_city_decoration_level")
    for _, v in pairs(config) do
        if tonumber(v.level) == tonumber(level) then 
            return v
        end
    end
    return nil
end

function SkyCityOrnamentController:getAllLevelConfig()
    local config = luaXmlController:getGroupByKey("luaxml_sky_city_decoration_level")
    return config
end

-- 初始化装饰物
function SkyCityOrnamentController:InitSkyCityDecorations( arr )
    self.ornaments = {}
    if arr == nil then return end
    for _, v in ipairs(arr) do
        self:updateOneDecoration(v)
    end
end

function SkyCityOrnamentController:updateOneDecoration(v)
    if table.isNilOrEmpty(v) then return end
    if v.num and tonumber(v.num) == 0 then
        self.ornaments[v.uuid] = nil
        return
    end
    local d = {}
    d.uuid = v.uuid
    -- d.sourceType = tonumber(v.sourceType)
    -- d.sourceId = v.sourceId
    d.level = tonumber(v.level)
    d.createTime = tonumber(v.createTime)
    d.landIndex = tonumber(v.landIndex)
    d.configId = v.configId
    d.flip =  v.flip
    d.config = self:findConfigById(v.configId)
    if d.config ~= nil then 
        d.searchName = getLang(d.config.name)
    end
    if v.num and CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
        d.count = tonumber(v.num)
    end
    self.ornaments[v.uuid] = d
end

function SkyCityOrnamentController:setInnerCityType(type)
    self.innerCityType = atoi(type)
end

function SkyCityOrnamentController:isOthersInnerCity()
    return self.innerCityType == 1
end

function SkyCityOrnamentController:getOrnamentNum(quality)
    if self.ornaments == nil then return 0 end
    local num = 0
    if quality == nil then 
        -- return #self.ornaments
        for _, v in pairs(self.ornaments) do
            num = num + 1
        end
        return num
    end
    for _, v in pairs(self.ornaments) do
        if v.config ~= nil then 
            if v.config.quality == quality then 
                num = num + 1
            end
        end
    end
    return num
end

function SkyCityOrnamentController:isUseDecorations(data)
    return data.landIndex > 0
end

function SkyCityOrnamentController:findOrnamentDataByUUID(uuid)
    if self.ornaments == nil then 
        return nil
    end
    return self.ornaments[uuid]
    -- for _, v in pairs(self.ornaments) do
    --     if v.uuid == uuid then 
    --         return v
    --     end
    -- end
    -- return nil
end

function SkyCityOrnamentController:findOrnamentDatasByTypeAndName(selectType, excludeType, excluedUsed, searchName)
    local temp = self:findOrnamentDatasByType(selectType, excludeType, excluedUsed)
    local rel = {}
    
    for _, v in pairs(temp) do
        if v.searchName ~= nil then 
            -- dump(string.match(v.config.searchName, searchName), "搜索结果")
            if string.match(v.searchName, searchName) then
                table.insert(rel, v)
            end
        end
    end
    return rel
end

function SkyCityOrnamentController:findOrnamentDatasByType(selectType, excludeType, excluedUsed)
    if self.ornaments == nil then 
        return {}
    end

    if selectType == "all" then 
        return self.ornaments
    end

    if selectType ~= nil then 
        local rel = {}
        for _, v in pairs(self.ornaments) do
            if v.config ~= nil and tonumber(v.config.type) == tonumber(typeid) then 
                if excluedUsed then 
                    if not self:isUseDecorations(v) then 
                        table.insert(rel, v)
                    end
                else
                    table.insert(rel, v)
                end
            end
        end
        return rel
    end

    if excludeType ~= nil then 
        local rel = {}
        for _, v in pairs(self.ornaments) do
            if v.config ~= nil and tonumber(v.config.type) ~= tonumber(excludeType) then 
                if excluedUsed then 
                    if not self:isUseDecorations(v) then 
                        table.insert(rel, v)
                    end
                else
                    table.insert(rel, v)
                end
            end
        end
        return rel
    end
end

function SkyCityOrnamentController:openOrnamentInfoView(data, isSelf)
    local view = Drequire("game.SkyCity.Ornament.SkyCityOrnamentInfo"):create(data, isSelf)
    PopupViewController:addPopupView(view)
end

function SkyCityOrnamentController:reqCityDetail(placeIndex, retractIndex)
    utils.requestServer('skyCity_decoration.cityDetail', 
    nil, nil, function ( tbl, params )

        self.islandSkin = tonumber(tbl.islandSkin or 0)
        if not table.isNilOrEmpty(tbl.skyCityDetail) then
            self:InitSkyCityDecorations(tbl.skyCityDetail)
        end
        if tbl.userSkyCityHonor then
            if not  SkyCityEntranceController:getPlayerInfo().initSkyCityHonor then 
                SkyCityEntranceController:getPlayerInfo().initSkyCityHonor = true
                SkyCityEntranceController:getPlayerInfo().prevSkyCityHonor = atoi(tbl.userSkyCityHonor)
            end
            SkyCityEntranceController:getPlayerInfo().skyCityHonor = atoi(tbl.userSkyCityHonor)
        end
        local opt = {
            placeIndex = placeIndex,
            retractIndex = retractIndex,
        }
        gNotifierCenter:trigger("SkyInnerCityView:updateData", opt)
    end)
end

function SkyCityOrnamentController:getDecorationStackMaxNum()
    return self.decorationStackMaxNum or 1
end

function SkyCityOrnamentController:getDecomposeMaxNum()
    return self.decomposeMax or 1
end

function SkyCityOrnamentController:getOrnamentCount(uuid)
    if self.ornaments == nil then 
        return nil
    end
    local d = self.ornaments[uuid]
    if not d then 
        return nil
    end
    for _, v in pairs(self.ornaments) do
        if v.configId == d.configId and v.level == d.level+1 then 
            return v.count
        end
    end
    return nil
end

function SkyCityOrnamentController:getPlayerInfo(data)
    utils.requestServer('get.user.info', 
    {{"uid", CCString:create(data)}}, nil, function ( tbl, params )
        if not table.isNilOrEmpty(tbl.skyCityDetail) then
            self.othersOrnaments = {}
            for _, v in ipairs(tbl.skyCityDetail) do
                v.landIndex = atoi(v.landIndex)
                v.config = self:findConfigById(v.configId)
                self.othersOrnaments[v.configId] = v
            end
        end
        if tbl.userSkyCityHonor then
            self.othersSkyCityHonor = atoi(tbl.userSkyCityHonor)
        end
        gNotifierCenter:trigger("SkyInnerCityView:updateData")
    end)
end

function SkyCityOrnamentController:reqList(callback)
    utils.requestServer('skyCity_decoration.list', nil, nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        if callback then
            self:InitSkyCityDecorations(tbl.userDecorations)
            callback(self.ornaments)
        end
    end)
end

function SkyCityOrnamentController:reqUpdate(uuid, callback)
    utils.requestServer('skyCity_decoration.upgrade', 
    {{"uuid", CCString:create(uuid)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        local curData = self.ornaments[tbl.uuid]
        if curData.landIndex ~= nil and curData.landIndex > 0 then 
            self.ornaments[tbl.uuid].level = tonumber(tbl.level)
        else
            self:updateOneDecoration(tbl.newDecoration)
            self.ornaments[tbl.uuid].level = tonumber(tbl.level)
            if tbl.remainNum then
                local remainNum = atoi(tbl.remainNum)
                if remainNum > 0 then
                    self.ornaments[tbl.uuid].count = remainNum
                else
                    self.ornaments[uuid] = nil
                end
            end
        end
        if callback then
            callback(tbl)
        end
    end)
end

function SkyCityOrnamentController:reqDecompose(uuid,num,callback)
    local param = {{"uuid", CCString:create(uuid)}}
    if CCCommonUtilsForLua:isFunOpenByKey("decoration_stack") then
        param = {{"uuid", CCString:create(uuid)},{"num", CCInteger:create(num)}}
    end
    utils.requestServer('skyCity_decoration.decompose',param, nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        local remainNum = atoi(tbl.remainNum)
        if remainNum > 0 then
            self.ornaments[uuid].count = remainNum
        else
            self.ornaments[uuid] = nil
        end
        if callback then
            callback(tbl)
        end
    end)
end



-- 替换（空装饰品替换有地的装饰品 被替换的装饰品 要拔起来 要放的位置 可能跟 被替换的装饰品位置不一样）
function SkyCityOrnamentController:new_reqReplace(index, uuid, replaceUuid,succCallback, failCallback)
    utils.requestServer('skyCity_decoration.replace',
    {{"uuid", CCString:create(uuid)}, {"index", CCInteger:create(index)},{"replaceUuid", CCString:create(replaceUuid)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end
        if succCallback ~= nil then 
            succCallback()
        end

        if  tbl.stackMaxArr then 
            gNotifierCenter:trigger("MsgSkyInnerCityTileRetractCheck", tbl)
        end 
      

        self:reqCityDetail(index, nil)
        gNotifierCenter:trigger("MsgSkyInnerCityTilePlaceBack", tbl)
    end)
end  

-- 移动（有地装饰品移动到空地）
function SkyCityOrnamentController:new_reqMove(index, uuid, succCallback, failCallback)
    utils.requestServer('skyCity_decoration.move',
    {{"uuid", CCString:create(uuid)}, {"index", CCInteger:create(index)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end
        if succCallback ~= nil then 
            succCallback()
        end
        self:reqCityDetail(index, nil)
        gNotifierCenter:trigger("MsgSkyInnerCityTilePlaceBack", tbl)
    end)
end  


-- 空装饰品放到空地
function SkyCityOrnamentController:new_reqPlace(index, uuid, succCallback, failCallback)
    utils.requestServer('skyCity_decoration.place',
    {{"uuid", CCString:create(uuid)}, {"index", CCInteger:create(index)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end
        if succCallback ~= nil then 
            succCallback()
        end
        self:reqCityDetail(index, nil)
        gNotifierCenter:trigger("MsgSkyInnerCityTilePlaceBack", tbl)
    end)
end  

function SkyCityOrnamentController:reqPlace(index, uuid, succCallback, failCallback)
    utils.requestServer('skyCity_decoration.place',
    {{"uuid", CCString:create(uuid)}, {"index", CCInteger:create(index)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end
        if succCallback ~= nil then 
            succCallback()
        end
        self:reqCityDetail(index, nil)
        gNotifierCenter:trigger("MsgSkyInnerCityTilePlaceBack", tbl)
    end)
end

function SkyCityOrnamentController:new_flip(uuid,succCallback, failCallback)
    utils.requestServer('skyCity_decoration.flip',
    {{"uuid", CCString:create(uuid)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end
        if succCallback ~= nil then 
            succCallback()
        end
        self:reqCityDetail(index, nil)
        gNotifierCenter:trigger("MsgSkyInnerCityTilePlaceBack", tbl)
    end)
end

function SkyCityOrnamentController:reqRetract(index, succCallback, failCallback)
    local param = {{"index", CCInteger:create(index)}}
    utils.requestServer('skyCity_decoration.retract', param, nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            if failCallback ~= nil then 
                failCallback()
            end
            return
        end

        local  landIndex = self.ornaments[tbl.uuid].landIndex
        self.ornaments[tbl.uuid].landIndex = -1
        
       -- gNotifierCenter:trigger("MsgSkyInnerCityTileCleanTiled",{index = landIndex,range = self.ornaments[tbl.uuid].config.massif}) 

        self:reqCityDetail(nil, index)
        if succCallback ~= nil then 
            succCallback()
        end
        gNotifierCenter:trigger("MsgSkyInnerCityTileRetractCheck", tbl)
        gNotifierCenter:trigger("tilePlaceRetractBack", landIndex)
        
    end)
end

return SkyCityOrnamentController