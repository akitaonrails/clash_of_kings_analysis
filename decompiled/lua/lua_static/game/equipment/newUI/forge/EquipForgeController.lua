-- @Author: yanwei
-- @Date: 2022-12-20 16:20:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-12-20 16:20:51
-- 装备锻造
local EquipForgeController = class('EquipForgeController')
local UnlockController = require('unlock_system.UnlockController')
local _instanceObj = nil
function EquipForgeController:getInstance()
    if not _instanceObj then
        _instanceObj = EquipForgeController.new()
        guiCommonGlobal.controllerAutoPurge(_instanceObj)
        _instanceObj:init()
    end
    return _instanceObj
end

function EquipForgeController:purge()
    _instanceObj = nil
end

function EquipForgeController:ctor()
    
end

function EquipForgeController:init()
    self.m_configModel = require('game.equipment.newUI.forge.EquipForgeConfig'):create()
end

function EquipForgeController:getConfigModel()
    return self.m_configModel
end

function EquipForgeController:isOpen()
    local open = isFunOpenByKey('equipment_newforge')

    return open
end

--跳到主界面
function EquipForgeController:openMainView(param)
    if not self:isOpen() then
        return
    end
    local view = Drequire('game.equipment.newUI.forge.EquipForgeMainView'):create(param)
    PopupViewController:addPopupInView(view)
end

 -- 图鉴列表
function EquipForgeController:setEquipForgeAtlasData()
    

    if  self.equipAtlasTbl and   next(self.equipAtlasTbl) ~= nil then 

       return self.equipAtlasTbl
    end 
    local configs =  self.m_configModel:getEquipmentCollectionCfg()
     
     self.equipAtlasTbl = {} 
     
     for  k,v in pairs(configs) do 
        
        if not self.equipAtlasTbl[v.group] then 
            self.equipAtlasTbl[v.group] =  {}
        end 

        if v.show == "1" then 

            local data = {forgeCfg = v}
            if v.type == '1' then
                -- 套件
                local suit_group = v.suit_group
                local suits = self.m_configModel:getSuitGroupCfgByGroupAtlas(suit_group)
                -- 排序
                table.sort(suits, function(a, b)
                    return tonumber(a.suit_color)<tonumber(b.suit_color)
                end)
                data.suits = suits -- 套装信息
            elseif v.type == '2' then
                -- 装备
                local equipId = v.equipment
                local equipData = EquipmentController:getEquipAtalsDataById(equipId)
                data.equip = equipData
            end

            self.equipAtlasTbl[v.group][#self.equipAtlasTbl[v.group] + 1] = data 
        end  
       
     end 
     

     for k, v in pairs(self.equipAtlasTbl) do
           -- body

           table.sort(v,function(a,b)
              return  tonumber(a.forgeCfg.order) > tonumber(b.forgeCfg.order)
           end ) 
     end
    

     return self.equipAtlasTbl
   
end 
-- 锻造列表
function EquipForgeController:getForgeList(group)
    group = tostring(group or '1')
    local forgeCfg = self.m_configModel:getEquipmentNewForgeCfg()
    local ret = {}
    local isTest = utils.isTestServer()
    for k,v in pairs(forgeCfg) do
        local server = v.online
        if isTest then
            server = v.test
        end
        local isOpen = CCCommonUtilsForLua:call("checkServer", server)
        isOpen = isOpen and (v.group == group and v.show == '1')
        if isOpen then
            local data = {forgeCfg = v}
            local itemType = v.type
            local skipItem = false
            if itemType == '1' then
                -- 套件
                local suit_group = v.suit_group
                local suits = self.m_configModel:getSuitGroupCfgByGroup(suit_group)
                -- 排序
                table.sort(suits, function(a, b)
                    return tonumber(a.suit_color)<tonumber(b.suit_color)
                end)
                -- 解锁条件检查：任一 suit 条件不满足则整个 cell 不展示
                for _, suit in ipairs(suits) do
                    if suit.unlock_condition and suit.unlock_condition ~= '' then
                        local featureKey = 'forge_suit_' .. tostring(suit.id)
                        local passed = UnlockController.getInstance():checkWithDetail({
                            feature_key = featureKey,
                            scatter_spec_detail = suit.unlock_condition,
                        })
                        if not passed then
                            skipItem = true
                            break
                        end
                    end
                end
                data.suits = suits -- 套装信息
            elseif itemType == '2' then
                -- 装备
                local equipId = v.equipment
                local equipData = EquipmentController:getEquipDataById(equipId)
                data.equip = equipData
            end
            if not skipItem then
                table.insert(ret, data)
            end
        end
    end
    table.sort(ret, function (a, b)
        -- order
        return tonumber(a.forgeCfg.order or 0)>tonumber(b.forgeCfg.order or 0)
    end)
    return ret
end

function EquipForgeController:getForgeCfgById(forgeId)
    local cfg = self.m_configModel:getEquipmentNewForgeCfgById(forgeId)
    return cfg
end

function EquipForgeController:checkIsShowForgeById(forgeId)
    local v = self:getForgeCfgById(forgeId)
    if table.isNilOrEmpty(v) then return end
    local tabIdx = tonumber(v.group)
    local listData = self:getForgeList(tabIdx)
    for index, value in ipairs(listData) do
        if value.forgeCfg and value.forgeCfg.id == forgeId then
            return value,tabIdx
        end
    end
    return nil
end

function EquipForgeController:parseSuitProsData(suitInfo)
    -- 解析属性数据
    local equipColor = suitInfo.suit_color
    local res = {}
    if suitInfo.suit_num and suitInfo.suit_para then
        local suit_num = string.split(suitInfo.suit_num, ';')
        local suit_para = string.split(suitInfo.suit_para, ';')
        local suit_show = string.split(suitInfo.suit_show, ';')
        for i = 1, #suit_num do
            local numInfo = string.split(suit_num[i], '#')
            local paraInfo = string.split(suit_para[i], '#')
            local showInfo = string.split(suit_show[i], '#')
            local data = {value = numInfo[1], num = numInfo[2], para = paraInfo[2], show = showInfo[2]}
            data.equipColor = equipColor
            table.insert(res, data)
        end
    elseif suitInfo.suit_num1 and suitInfo.suit_para1 then
        --这里有个非常牛逼的特殊处理，任何修改这部分的人都要小心
        --如果配置表里面 没有 suit_num1 和 suit_para1 字段，那么在铁匠铺-》套装-》特殊改造中，
        --新增加的套装，就会出现数据刷新问题，反复切换tab就能看到不正常了。
        --但是 suit_num1 和 suit_para1 字段，你不一定用得上，
        --为了保证显示正常，同时又能有一些自定义的功能，在弑神套装中，两个参数为0
        --如果你想加其他的特殊处理，可以再定义其他的默认值，或者将这块糟糕的逻辑重新改写
        if suitInfo.suit_num1=="0" and suitInfo.suit_para1=="0" then 
            for i=1,6 do
                table.insert(res, {show = '52045628', value = i, equipColor = equipColor})
            end
        else
            for i = 1, 3 do
                if suitInfo['suit_num'..i] then
                    local data = {value = i*2, num = suitInfo['suit_num'..i], para = suitInfo['suit_para'..i], show = suitInfo['suit_show'..i]}
                    data.equipColor = equipColor
                    table.insert(res, data)
                end
            end
        end
    else
        --特殊装备改造 中,有的套装无任何默认继承的套装，所以显示默认的文本
        --策划需求：此情况下，显示6个装套集成属性描述文本
        for i=1,6 do
            table.insert(res, {show = '52045628', value = i, equipColor = equipColor})
        end
    end
    return res
end

function EquipForgeController:parseEquipProsData(equipInfo)
    --解析装备属性
    local ret = {}
    -- 固定
    for i = 1, 6 do
        local show = equipInfo['show'..i]
        if not string.isNilOrEmpty(show) then
            local tempData = {}
            tempData.type = 'fixed'
            tempData.title = equipInfo['show'..i]
            tempData.num = equipInfo['num'..i]
            tempData.para = equipInfo['para'..i]
            tempData.color = tonumber(equipInfo.color)
            table.insert(ret, tempData)
        end
    end
    -- 重铸
    if equipInfo.ran_num then
        for i=1,tonumber(equipInfo.ran_num) do
            local tempData = {}
            tempData.type = 'random'
            tempData.title = "260006" --260006=随机属性
            tempData.num = "+ ? ?"
            tempData.para = ""
            tempData.color = tonumber(equipInfo.color)
            table.insert(ret , tempData)
        end
    end
    -- 额外属性
    if equipInfo.retrofit == '1' then
        local attribute_id = equipInfo.attribute_id
        attribute_id = string.split(attribute_id, ';')
        for i = 1, #attribute_id do
            local tempData = {}
            tempData.type = 'extra'
            tempData.title = "52376326" --52376326=额外属性
            tempData.num = "+ ? ?"
            tempData.para = ""
            tempData.color = tonumber(equipInfo.color)
            table.insert(ret , tempData)
        end
    end

    return ret
end

return EquipForgeController