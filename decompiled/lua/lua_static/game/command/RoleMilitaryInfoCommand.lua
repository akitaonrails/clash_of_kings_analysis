--[[
    RoleMilitaryInfoCommand
    领主详情-军事能力-协议
]]

--[[
    "RoleMilitaryInfoCommand dict" = {

    }
]]

local RoleMilitaryInfoCommand = class("RoleMilitaryInfoCommand", LuaCommandBase)

function RoleMilitaryInfoCommand.create(params)
    local cmd = RoleMilitaryInfoCommand.new()
    cmd:initWithName("millitarypower")

    -- dump(params, "RoleMilitaryInfoCommand")
    if params then
        if params.generalId and params.generalId ~= "" then
            cmd:putParam("generalId", CCString:create(params.generalId))
        end

        if params.petDragonUid and params.petDragonUid ~= "" then
            cmd:putParam("petDragonUid", CCString:create(params.petDragonUid))
        end

        if params.aormationId and params.aormationId ~= "" then
            cmd:putParam("aormationId", CCString:create(params.aormationId))
            if isFunOpenByKey('formation_train') then
                local formationTrain = tonumber(params.aormationId)
                if formationTrain then
                    cmd:putParam("formationTrain",CCInteger:create(formationTrain))
                end
            end 
        end

        if params.queryOnlyGeneral then -- 单独获取英雄数据，只要有queryOnlyGeneral就是只获取英雄数据，与具体数值无关
            cmd:putParam("queryOnlyGeneral", CCInteger:create(params.queryOnlyGeneral))
        end

        if params.forHeroChange then -- 
            cmd:putParam("forHeroChange", CCInteger:create(params.forHeroChange))
        end
    end

	return cmd
end

function RoleMilitaryInfoCommand:handleReceive( dict )
    -- dump(dictToLuaTable(dict), "RoleMilitaryInfoCommand dict", 10)
    local params, params_dict = self:parseMsg(dict)
    if type(params) == "boolean" then
        return params
    end

    local infoDic = params["infoDic"]
    if infoDic then
        if infoDic["forHeroChange"] == nil then
            CCSafeNotificationCenter:postNotification("RoleMilitaryInfoView.updateTableView", params_dict:objectForKey("data"))
        else
            -- dump(dictToLuaTable(params_dict), "RoleMilitaryInfoCommand params_dict", 10)
            CCSafeNotificationCenter:postNotification("RoleChangeHeroView.updateTableView", params_dict)
        end
    end

	return true
end

return RoleMilitaryInfoCommand