local MailConfigManager = class("MailConfigManager")

local mailConfigManager= nil
local baseHeight = 120
local extraAddHeight = 60
local defaultShow = 4

function MailConfigManager.getManager()
    if not mailConfigManager then
        mailConfigManager = MailConfigManager.new()
    end

    return mailConfigManager
end

function MailConfigManager:ctor()

end

function MailConfigManager:getConfigDesData(configType)
    local xmlData = CCCommonUtilsForLua:getGroupByKey("mail_detail_config")
    local configDesData = {}
    for id, data in ipairs4ScatteredT(xmlData) do
        if data.type == configType and self:isConfigReady(id) then
            local icons = splitString(data.Icon, "|")
            local descs = splitString(data.des, "|")
            if #icons == #descs then
                for index, icon in ipairs(icons) do
                    table.insert(configDesData, {["icon"] = icon, ["desc"] = descs[index]})
                end
            end
        end
    end
    return configDesData
end

function MailConfigManager:isConfigReady(configId)
    local switch = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "switch")
    local dyRes = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", configId, "dyRes")
    local switchOk = CCCommonUtilsForLua:isFunOpenByKey(switch)
    if switch == "" then switchOk = false end
    local dyResOk = DynamicResourceController2:call("checkDynamicResource", dyRes)
    if dyRes == "" then dyResOk = true end
    return switchOk and dyResOk
end

function MailConfigManager:getConfigHeight(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if data.config then
            local configHeight = 0
            for index, value in ipairs(data.config) do
                if self:isConfigReady(value.id) then
                    local num = #value.num
                    local extraHeight = 0
                    local extraNum = num - defaultShow
                    if extraNum > 0 then
                        extraHeight = math.ceil(extraNum / 2) * extraAddHeight
                    end
                    configHeight = baseHeight + extraHeight
                end
            end
            dict:setObject(CCString:create(tostring(configHeight)), "configHeight")
        end
    end
end

function MailConfigManager:getConfigHeightByLua(data)
    local configHeight = 0
    if data then
        if data.config then
            for index, value in ipairs(data.config) do
                if self:isConfigReady(value.id) then
                    local num = #value.num
                    local extraHeight = 0
                    local extraNum = num - defaultShow
                    if extraNum > 0 then
                        extraHeight = math.ceil(extraNum / 2) * extraAddHeight
                    end
                    configHeight = baseHeight + extraHeight
                end
            end
        end
    end
    return configHeight
end

--index小的显示在上面
--index大的显示在下面
local function sortByIndex(before, next)
    local bIndex = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", before.id, "index")
    local nIndex = CCCommonUtilsForLua:call("getPropByIdGroup", "mail_detail_config", next.id, "index")
    return atoi(nIndex) < atoi(bIndex) 
end

function MailConfigManager:getConfigNode(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if data.config then
            table.sort(data.config, sortByIndex)
            
            local configHeight = 0
            local node = cc.Node:create()
            for index, value in ipairs(data.config) do
                if self:isConfigReady(value.id) then
                    local num = #value.num
                    local extraHeight = 0
                    local extraNum = num - defaultShow
                    if extraNum > 0 then
                        extraHeight = math.ceil(extraNum / 2) * extraAddHeight
                    end

                    local cell = Drequire("game.Mail.DetailConfigCell"):create(value, data.attack)
                    cell:setPosition(0, configHeight)
                    node:addChild(cell)
                    configHeight = baseHeight + extraHeight
                end
            end
            dict:setObject(node, "configNode")
            dict:setObject(CCString:create(tostring(configHeight)), "configHeight")
        end
    end
end

function MailConfigManager:getConfigNodeByLua(data)
    if data and data.config then
        table.sort(data.config, sortByIndex)
        
        local configHeight = 0
        local node = cc.Node:create()
        for index, value in ipairs(data.config) do
            if self:isConfigReady(value.id) then
                local num = #value.num
                local extraHeight = 0
                local extraNum = num - defaultShow
                if extraNum > 0 then
                    extraHeight = math.ceil(extraNum / 2) * extraAddHeight
                end

                local cell = Drequire("game.Mail.DetailConfigCell"):create(value, data.attack)
                cell:setPosition(0, configHeight)
                node:addChild(cell)
                configHeight = baseHeight + extraHeight
            end
        end
        return node, configHeight
    end
end

return MailConfigManager