
local SkyCityBagController = class("SkyCityBagController")
SkyCityBagControllerIns =  SkyCityBagControllerIns or nil

-------------------------------------------------------------------
local SkyCityBagRewardGetAwardCommand = class("SkyCityBagRewardGetAwardCommand", LuaCommandBase)
function SkyCityBagRewardGetAwardCommand:create(rewardId,callBack,isSortReward)
    local ret = SkyCityBagRewardGetAwardCommand.new()
    ret:putParam("rewardId", CCString:create(rewardId))
    ret:initWithName("resource.client.reward.get.award")
    ret.callBack = callBack
    ret.isSortReward = isSortReward
    return ret
end

function SkyCityBagRewardGetAwardCommand:handleReceive(dict)
    local tbl, params = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    local rewardId = tbl.infoDic.rewardId
    local rewardData = {}
    for index, value in ipairs(tbl.award) do
        local obj = {}
        obj.type = tostring(value.type)
        obj.value = {}
        if value.value.id == nil then 
            obj.value.num = tonumber(value.value)
            obj.itemNum = tonumber(value.value)
        else
            obj.value.num = tonumber(value.value.num)
            obj.value.id = tostring(value.value.id)
            obj.id = tostring(value.value.id)
            obj.itemId = value.value.id
            obj.itemNum = tonumber(value.value.num)
            if not string.isNilOrEmpty(value.value.show_num) then
                obj.value.num = tonumber(value.value.show_num)
                -- obj.show_num = tonumber(value.value.show_num)
                obj.value.rate = value.value.show_num
            end
        end
        table.insert(rewardData, obj)
    end

    if self.isSortReward then
        local goodsctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
        local function sortFunc(a, b)
            if a.type == b.type and tonumber(a.type) == RewardTypeConfig.R_DECORATIONS then
                local goodsData1 = goodsctl:findConfigById(a.value.id)
                local goodsData2 = goodsctl:findConfigById(b.value.id)
                if tonumber(goodsData1.quality) == tonumber(goodsData2.quality) then
                    return tonumber(goodsData1.id) < tonumber(goodsData2.id)
                end
                return tonumber(goodsData1.quality) < tonumber(goodsData2.quality)
            else
                return a.id < b.id
            end
        end
        table.sort(rewardData, sortFunc)
    end

    SkyCityBagController:getInstance():setRewardAward(rewardId,rewardData)
    if self.callBack then
        self.callBack(rewardData)
    end
    return true
end

-------------------------------------------------------------------

function SkyCityBagController.getInstance()
	if  SkyCityBagControllerIns == nil then
        SkyCityBagControllerIns = SkyCityBagController.new()
	end
	return SkyCityBagControllerIns
end

function SkyCityBagController:ctor()
    self.rewardAwards = {}
end

function SkyCityBagController:openBagView(showIndex, onSelectCallback)
    local view = Drequire("game.SkyCity.Bag.SkyCityBagView"):create(showIndex, onSelectCallback)
    PopupViewController:addPopupInView(view)
end

function SkyCityBagController:findConfigById(id)
    local config = luaXmlController:getGroupByKey("luaxml_sky_city_goods")
    return config[id]
end

function SkyCityBagController:getGoodBgByQuality(quality)
    -- if tonumber(quality) == 1 then 
    --     return "Common666_wupin_BG_lv.png"
    -- end
    if tonumber(quality) == 2 then 
        return "Common666_wupin_BG_lan.png"
    end
    if tonumber(quality) == 3 then 
        return "Common666_wupin_BG_zi.png"
    end
    if tonumber(quality) == 4 then 
        return "Common666_wupin_BG_hong.png"
    end
    if tonumber(quality) == 5 then 
        return "Common666_wupin_BG_jin.png"
    end
    return "Common666_wupin_BG_lv.png"
end

function SkyCityBagController:InitSkyCityItems( arr )
    self.goods = {}
    for _, v in pairs(arr) do
        local d = {}
        d.uuid = v.uuid
        d.itemId = v.itemId
        d.createTime = tonumber(v.createTime)
        d.count = tonumber(v.count)
        d.config = self:findConfigById(v.itemId)
        if d.config ~= nil then 
            d.searchName = getLang(d.config.name)
        end
        table.insert( self.goods, d)
    end
    -- dump(self.goods)
end

function SkyCityBagController:getGoodDatasByTypeAndName(typeid, searchName)
    local temp = self:getGoodDatasByType(typeid)
    local rel = {}
    for _, v in pairs(temp) do
        -- dump(searchName, "搜索名")
        if v.config ~= nil and v.config.searchName ~= nil then 
            -- dump(string.match(v.config.searchName, searchName), "搜索结果")
            if string.match(v.config.searchName, searchName) then
                table.insert(rel, v)
            end
        end
    end
    return rel
end

function SkyCityBagController:getGoodDatasByType(typeid)
    if self.goods == nil then 
        return {}
    end

    if typeid == "all" then 
        return self.goods
    end

    local rel = {}
    for _, v in pairs(self.goods) do
        if v.config ~= nil and tonumber(v.config.type) == tonumber(typeid) then 
            table.insert(rel, v)
        end
    end
    return rel
end

function SkyCityBagController:useItem(uuid)
    utils.requestServer('skyCity_item.use', 
    {{"uuid", CCString:create(uuid)}},
     nil, function ( tbl, params )
        if nil ~= tbl.errorCode and tbl.errorCode ~= "" then
            LuaController:flyHint("", "", getLang(tbl.errorCode))
            return
        end
        --todo
        --目前没有任何使用后的处理逻辑
    end)
end

function SkyCityBagController:useBox(id)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(id))
    -- dump(tinfo)
    if tinfo then
        local cnt = tinfo:call("getCNT")
        local ToolNumSelectView = Drequire("game.CommonPopup.ToolNumSelectView")
        local limitNum = atoi( CCCommonUtilsForLua:call("getParamByGroupAndKey", "goods_limit", "itemId", tostring(id), "limitMax"))
        local min = math.min(tonumber(cnt), tonumber(limitNum))
        local view = ToolNumSelectView:create(tonumber(id), min, 0, ToolType.SkyCityBox)
        PopupViewController:addPopupView(view)
    end
    -- ToolController:call("useTool", id, 1, true)
end

function SkyCityBagController:showBoxInfo(id)
    local view = Drequire("game.SkyCity.Bag.SkyCityBagBoxInfoView"):create(id)
    PopupViewController:addPopupView(view)
end

function SkyCityBagController:onItemChange(arr)
    if self.goods == nil then 
        return {}
    end

    for _, v in pairs(arr) do
        for _, g in pairs(self.goods) do
            if g.uuid == v.uuid then 
                g.itemId = v.itemId
                g.count = tonumber(v.count)
            end
        end
    end

    gNotifierCenter:trigger("SkyCityBagItemChanged", arr)
end

function SkyCityBagController:reqGetAward(rewardId,callBack,isSortReward)
    local reqCmd = SkyCityBagRewardGetAwardCommand:create(rewardId,callBack,isSortReward)
    reqCmd:send()
end

-- 获取详情奖励列表
function SkyCityBagController:getRewardAwardById(rewardId)
    local awardData = self.rewardAwards[rewardId]
    return awardData
end

function SkyCityBagController:setRewardAward(rewardId,rewardData)
    if not string.isNilOrEmpty(rewardId) then
        self.rewardAwards[rewardId] = rewardData
    end
end

function SkyCityBagController:tryPlayBoxAnim(param)
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "SCInnerCity_slow_face")
    local data = dictToLuaTable(param)
    local toolInfo = ToolController:call("getToolInfoForLua", atoi(data.itemId))
    if toolInfo then
		local itemType = toolInfo:getProperty("type")
		if itemType==116 then --装饰品箱子
            local SkyCityBagBoxAnim = Drequire('game.SkyCity.Bag.SkyCityBagBoxAnim'):create(data, toolInfo)
            PopupViewController:addPopupView(SkyCityBagBoxAnim)
		end
	end
end

return SkyCityBagController