--@author: mm
--@date: 2017.02.13

--pre decl
--local tonumber = tonumber

--class
local BankConfig = BankConfig or {}

--fields
BankConfig.k3 = 86400 --结算周期(秒)
BankConfig.k4 = 86400 --X秒后开始接受结算，防止分钟级刷钱。

function BankConfig:init(params)
    if params == nil then
        return
    end

    Dprint("BankConfig:init(params)")
    local dataConfig = params:objectForKey("dataConfig")
    if dataConfig ~= nil then
        dataConfig = tolua.cast(dataConfig, "CCDictionary")
        local bi = dataConfig:objectForKey("bank_info")
        -- Dprint("bi=", bi)
        if nil ~= bi then
            local biDict = tolua.cast(bi, "CCDictionary")
            -- Dprint("biDict=", biDict)
            if nil ~= biDict then
                local biDictT = dictToLuaTable(biDict)
                -- Dprint("biDictT=", biDictT)
                if nil ~= biDictT then
                    self.k3 = tonumber(biDictT["k3"]) * 60
                    self.k4 = tonumber(biDictT["k4"]) * 60
                    Dprint("BankConfig:init k3/k4", self.k3, self.k4)
                end
            end
        end
    end
end

return BankConfig

