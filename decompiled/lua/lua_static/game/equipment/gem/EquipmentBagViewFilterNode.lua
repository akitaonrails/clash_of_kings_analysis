local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()
local save_key = "EquipmentBagViewFilterNode_save_select"

local EquipmentBagViewFilterNode = class("EquipmentBagViewFilterNode", cc.Layer)

function EquipmentBagViewFilterNode:create(param)
    local node = EquipmentBagViewFilterNode.new()
    node:initNode(param)
    return node
end

function EquipmentBagViewFilterNode:initNode(param)
    local FilterModelCtrl = Drequire("game.filter.gem.EquipmentBagFilterModelCtrl")
    self.m_modelCtrl = FilterModelCtrl.new() 
	self.m_modelCtrl:setXmlMode("gem_select")
    self.m_modelCtrl:loadSelect(save_key)
	local node = Drequire("game.filter.OwnerFilterNode"):create()
    self:addChild(node)
    param.parent:addChild(self)
    node:setOnClickConfirmCallback(function()
        self:onSearch()
    end)
    node:setOnClickBgCallback(function()
        self:onClickBg()
    end)
    node:refreshNode(self.m_modelCtrl:getModels(), self.m_modelCtrl)

    local function onNodeEvent(event)
        Dprint("@@ EquipmentBagViewFilterNode", event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            -- self:onCleanup()
         end
    end
    self:registerScriptHandler(onNodeEvent)
    
    self:search()
   
end

function EquipmentBagViewFilterNode:onClickBg()
    CCSafeNotificationCenter:postNotification("EquipmentBagViewFilterNode::onClickBg")
end


function EquipmentBagViewFilterNode:sortGemData(arr)
    -- 缓存英雄地图，避免重复查询
    if not self.heroMap then
        self.heroMap = {}
    end
    
    -- 获取装备UUID，处理nil情况
    local getEquipUuid = function(obj)
        return obj.equipUuid or ""
    end
    
    -- 条件1：按装备UUID存在性排序
    local condition1 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        if uuidA == "" and uuidB ~= "" then
            return false  -- uuidA为空时排在前面
        elseif uuidA ~= "" and uuidB == "" then
            return true  -- uuidB为空时排在后面
        end
        -- 两者都有或都无时，进入下一层条件
        return nil
    end
    
    -- 条件2：按宝石ID、品质等级、等级排序
    local condition2 = function(a, b)
        local idA = tonumber(a.id) or 0
        local idB = tonumber(b.id) or 0
        
        if idA ~= idB then
            return idA > idB  -- ID大的优先
        end
        
        local qualityA = tonumber(a.quality) or 0
        local qualityB = tonumber(b.quality) or 0
        
        if qualityA ~= qualityB then
            return qualityA > qualityB  -- 品质等级高的优先
        end
        
        local levelA = tonumber(a.level) or 0
        local levelB = tonumber(b.level) or 0
        
        return levelA > levelB  -- 等级高的优先
    end
    
    -- 条件3：检查装备是否在英雄身上
    local condition3 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        -- 缓存装备信息查询
        local _einfo1 = self.heroMap[uuidA]
        if not _einfo1 then
            _einfo1 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
            self.heroMap[uuidA] = _einfo1
        end
        
        local _einfo2 = self.heroMap[uuidB]
        if not _einfo2 then
            _einfo2 = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
            self.heroMap[uuidB] = _einfo2
        end
        
        -- 处理查询失败的情况
        local isOnA = _einfo1 and _einfo1:call("getBeOn") or false
        local isOnB = _einfo2 and _einfo2:call("getBeOn") or false
        
        if isOnA and isOnB then
            return nil  -- 都装备了，进入下一层条件
        elseif isOnA then
            return true   -- a装备了，排在前面
        elseif isOnB then
            return false  -- b装备了，a排在后面
        end
        -- 都没装备，进入下一层条件
        return nil
    end
    
    -- 条件4：按英雄等级和ID排序
    local condition4 = function(a, b)
        local uuidA = getEquipUuid(a)
        local uuidB = getEquipUuid(b)
        
        local _einfo1 = self.heroMap[uuidA] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidA)
        local _einfo2 = self.heroMap[uuidB] or EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", uuidB)
        
        local heroId1 = _einfo1 and _einfo1:call("getHeroId") or ""
        local heroId2 = _einfo2 and _einfo2:call("getHeroId") or ""
        
        if heroId1 == "" and heroId2 ~= "" then
            return true  -- heroId1为空排在前面
        elseif heroId1 ~= "" and heroId2 == "" then
            return false  -- heroId2为空排在后面
        elseif heroId1 ~= "" and heroId2 ~= "" then
            if heroId1 == heroId2 then
                return condition2(a, b)  -- 同一英雄，按宝石属性排序
            else
                -- 获取英雄信息并缓存
                local hero1 = HeroManager.getHeroInfoById(heroId1)
                local hero2 = HeroManager.getHeroInfoById(heroId2)
                
                -- 处理英雄信息不存在的情况
                local level1 = tonumber(hero1 and hero1.level) or 0
                local level2 = tonumber(hero2 and hero2.level) or 0
                
                if level1 ~= level2 then
                    return level2 < level1  -- 英雄等级低的排在前面
                end
                
                local id1 = tonumber(hero1 and hero1.id) or 0
                local id2 = tonumber(hero2 and hero2.id) or 0
                return id1 > id2  -- 英雄ID小的排在前面
            end
        end
        -- 都无英雄ID，按宝石属性排序
        return condition2(a, b)
    end
    
    -- 主比较函数
    local compare = function(a, b)
        -- 条件1：UUID存在性
        local result = condition1(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件3：装备是否在英雄身上
        result = condition3(a, b)
        if result ~= nil then
            return result
        end
        
        -- 条件4：英雄等级和ID
        result = condition4(a, b)
        if result ~= nil then
            return result
        end
        
        -- 最终条件：宝石属性
        return condition2(a, b)
    end
    
    -- 执行排序
    if CCCommonUtilsForLua:isFunOpenByKey("new_gem_sort") then
        table.sort(arr, compare)
    end
end



function EquipmentBagViewFilterNode:search()
    local temp = EquipmentGemController.Gems
    temp = self.m_modelCtrl:filter(temp)

    if CCCommonUtilsForLua:isFunOpenByKey("new_gem_sort") then
        self.heroMap = {}
        self:sortGemData(temp)
    else 
        temp = EquipmentGemController:sortAllGems(temp)
	end

   
    local dict = CCDictionary:create()
 
    if temp and #temp > 0 then
        dict:setObject(luaToArray(temp), "data")
    end
    CCSafeNotificationCenter:postNotification("EquipmentBagViewFilterNode::search", dict)
end

function EquipmentBagViewFilterNode:onSearch()
    self:search()
    self:onClickBg()
    CCSafeNotificationCenter:postNotification("EquipmentBagViewFilterNode::onSearch")
end

function EquipmentBagViewFilterNode:onEnter()
    gNotifierCenter:listen("gem_sort", self.search, self)
end

function EquipmentBagViewFilterNode:onExit()
	self.m_modelCtrl:saveSelect(save_key)
    gNotifierCenter:ignore("gem_sort", self.search, self)
end


return EquipmentBagViewFilterNode