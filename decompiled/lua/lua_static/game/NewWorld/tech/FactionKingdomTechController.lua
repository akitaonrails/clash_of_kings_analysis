--纷争科技 控制器

local FactionKingdomTechController = class("FactionKingdomTechController")

local _FactionKingdomTechController_ = _FactionKingdomTechController_ or nil

function FactionKingdomTechController.getInstance()
    if not _FactionKingdomTechController_ then
        _FactionKingdomTechController_ = FactionKingdomTechController.new()
		guiCommonGlobal.controllerAutoPurge(_FactionKingdomTechController_)
    end
    return _FactionKingdomTechController_
end

function FactionKingdomTechController:ctor()
    if self.config == nil then 
        self.config = luaXmlController:getGroupByKey("luaxml_clash_kingdom_science") or {}
        self:formatConfig()
    end
    -- dump("初始化")
end

function FactionKingdomTechController:purge()
    self.config = nil
    self.scienceData = nil 
end

function FactionKingdomTechController:formatConfig()
    self.fconfig = {}
    for _, v in pairs(self.config) do
        if self.fconfig[v.scienceId] == nil then 
            self.fconfig[v.scienceId] = {}
            self.fconfig[v.scienceId].maxLevel = 0
            self.fconfig[v.scienceId]['levels'] = {}
        end
        self.fconfig[v.scienceId]['levels'][tonumber(v.scienceLv)] = v
        self.fconfig[v.scienceId]['levels'][v.scienceLv] = v
        local l = tonumber(v.scienceLv) 
        if self.fconfig[v.scienceId].maxLevel < l then 
            self.fconfig[v.scienceId].maxLevel = l 
        end
    end
end

--获取科技界面
function FactionKingdomTechController:reqGetData()
    if self.config == nil then 
        self.config = luaXmlController:getGroupByKey("luaxml_clash_kingdom_science") or {}
        self:formatConfig()
    end
    -- dump(self.config)
    --[[
        tbl.sciences
        String scienceId   科技Id
	    int    scienceLv   科技等级
	    int    scienceExp  科技经验值
	    int    isRecommend 科技是否推荐 0.未推荐 1.推荐
    ]]
    utils.requestServer("cks_science.getData",nil,nil,function ( tbl )
        self.kingRecMaxNum = tonumber(tbl.kingRecMaxNum)
        dump(tbl)
        self.scienceData = tbl.sciences
        self.turn = tonumber(tbl.curTurn)
        CCSafeNotificationCenter:postNotification("FactionKingdomTech_Get_Data")
    end)
end

--国王推荐
function FactionKingdomTechController:reqRecomment(data)
    utils.requestServer("cks_science.recomment",{{"scienceId", CCString:create(data)}},nil,function ( tbl )
        --收到消息目前无用，此时重新拉取一下getdata数据
        self:reqGetData()
    end)
end

--捐献
function FactionKingdomTechController:reqDonate(sid, donateNum)
    utils.requestServer("cks_science.donate",
    {{"scienceId", CCString:create(sid)},{"donateNum", CCInteger:create(tonumber(donateNum))}}
    ,nil,function ( tbl )
        --收到消息目前无用，此时重新拉取一下getdata数据
        self:reqGetData()
    end)
end

function FactionKingdomTechController:canShowRecBtn()
    --只有国王能推荐
    local officer =  GlobalData:comFunc("getPlayerInfo",0):getProperty("officer")
    return  officer == "216000"
end


--打开推荐界面
function FactionKingdomTechController:openTechRecView(viewData)
    -- dump(viewData)
    local view = Drequire("game.NewWorld.tech.FactionKingdomTechRecommentView"):create(viewData)
    PopupViewController:addPopupInView(view)
end

--打开捐献界面
function FactionKingdomTechController:OpenDonateView(viewData)
    -- dump(viewData)
    local view = Drequire("game.NewWorld.tech.FactionKingdomTechDonateView"):create(viewData)
    -- dump(viewData)
    PopupViewController:addPopupView(view)
end

--获取纷争科技列表数据给视图
function FactionKingdomTechController:getTechDataForView()
    if self.scienceData == nil then return {} end
    -- dump(#self.scienceData)
    self.viewData = {}
    self.recData = {}
    self.noRecData = {}
    for _, v in pairs(self.scienceData) do
        local d = {}
        --来源服服务器
        d.scienceId = v.scienceId
        d.scienceLv = tonumber(v.scienceLv)
        d.scienceExp = tonumber(v.scienceExp)
        d.isRecommend = tonumber(v.isRecommend)
        --来源于配置表
        local configData = self:findScienceConfigByIdAndLv(d.scienceId, d.scienceLv)
        d.isMaxLv = self:isMaxLevel(d.scienceId, d.scienceLv) --是否为最大等级
        d.nextCosts = self:getNextLevelCosts(d.scienceId, d.scienceLv) --下一级所需要的花费
        d.nextConfig = self:getNextLevelData(d.scienceId, d.scienceLv) --下一级的配置数据
        d.name = configData.name
        d.description = configData.description
        d.icon = configData.icon
        d.index = tonumber(configData.index)
        d.turn = self:getNextLevelTurn(d.scienceId, d.scienceLv)
        d.effectIds = configData.effectIds
        d.effectValues = configData.effectValues
        d.kingdomScore = configData.kingdomScore
        -- table.insert(self.viewData,d)
        if d.isRecommend == 1 then 
            table.insert(self.recData,d)
        else
            table.insert(self.noRecData,d)
        end
    end

    table.sort(self.recData, function(a,b)
        return a.index < b.index
    end)
    table.sort(self.noRecData, function(a,b)
        return a.index < b.index
    end)

    for _, v in ipairs(self.recData) do
        table.insert(self.viewData,v)
    end

    for _, v in ipairs(self.noRecData) do
        table.insert(self.viewData,v)
    end

    -- table.sort(self.viewData, function(a,b)
    --     return a.index < b.index
    -- end)
    -- dump(self.viewData)
    return self.viewData
end

--根据科技id查找数据
function FactionKingdomTechController:findScienceById(sid)
    return self:findScienceByIdAndLv(sid, "0")
end

--根据科技id和level查找数据
function FactionKingdomTechController:findScienceConfigByIdAndLv(sid, lv)
    if self.config == nil then return nil end
    return self.fconfig[sid].levels[lv]
    -- for _, v in pairs(self.config) do
    --     if v.scienceId==tostring(sid) and v.scienceLv == tostring(lv) then 
    --         return v
    --     end
    -- end
    -- return nil
end

--根据科技id和level +1，判断当前level是否为最大的level
--最后一个level等级 取不到 level + 1 的配置数据
function FactionKingdomTechController:isMaxLevel(sid, lv)
    return self.fconfig[sid].maxLevel <= tonumber(lv)
    -- local configData = self:findScienceConfigByIdAndLv(sid, lv + 1 )
    -- return configData == nil
end

function FactionKingdomTechController:getNextLevelCosts(sid, curLv)
    if self:isMaxLevel(sid, curLv) then return nil end 
    -- dump(self.fconfig)
    return self.fconfig[sid].levels[curLv+1].itemCosts
    -- local configData = self:findScienceConfigByIdAndLv(sid, curLv+1 )
    -- if configData == nil then return 0 end
    -- return configData.itemCosts
end

function FactionKingdomTechController:getNextLevelData(sid, curLv)
    if self:isMaxLevel(sid, curLv) then 
        return nil 
    end 
    return self.fconfig[sid].levels[curLv+1]
    -- local configData = self:findScienceConfigByIdAndLv(sid, curLv+1 )
    -- return configData
end

function FactionKingdomTechController:getNextLevelTurn(sid, curLv)
    if self:isMaxLevel(sid, curLv) then 
        return tonumber( self.fconfig[sid].levels[curLv].turn )
    end 
    return tonumber( self.fconfig[sid].levels[curLv+1].turn )
    -- local configData = self:findScienceConfigByIdAndLv(sid, curLv+1 )
    -- return configData
end

function FactionKingdomTechController:getMaxLevelById(sid)
    -- dump(self.config)
    if self.config == nil then return nil end
    return self.fconfig[sid].maxLevel
    -- for _, v in pairs(self.config) do
    --     if v.scienceId==sid and self:isMaxLevel(v.scienceId, v.scienceLv) then 
    --         return tonumber(v.scienceLv)
    --     end
    -- end
    -- return 0
end

--获取代币的itemId
function FactionKingdomTechController:getItemCostsId()
    if self.config == nil then return nil end
    if self.CostsId ~= nil then return self.CostsId end
    for _, v in pairs(self.config) do
        local itemCosts = v.itemCosts
        local items = string.split(itemCosts,"|")
        local itemData = string.split(items[1],";")
        self.CostsId = itemData[1]
        return self.CostsId
    end
end

--获取物品数量
function FactionKingdomTechController:getItemNumById( itemId )
	local info = ToolController:call("getToolInfoByIdForLua",tonumber(itemId))
	local itemNum = (info == nil) and 0 or info:call("getCNT")
	return itemNum
end

return FactionKingdomTechController