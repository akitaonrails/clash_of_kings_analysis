
local AlchemyWorkShopModel = class("AlchemyWorkShopModel")

function AlchemyWorkShopModel:ctor()
    self:initData()
end

function AlchemyWorkShopModel:initData()
    self.formulaData = {}
    self.queueData = {}
end

function AlchemyWorkShopModel:setFormulaData(data)
    local formulaNum = 0
    local proficiency = 0
    if data.arrs then
        self.formulaData = data.arrs
        for k, v in ipairs(data.arrs) do
            if v.state == "1" then
                formulaNum = formulaNum + 1
            end
            proficiency = proficiency + atoi(v.proficiency)
        end
    end
    if data.records then
        self.records = data.records
    end

    self.extraRewards = ""

    if data.extraRewards then
        self.extraRewards = data.extraRewards
    end

    -- conf_k5="1;1;0|2;5;5|1;1;0|2;5;5|2;5;5"
    if data.conf_k5 then
        self.queue = {}
        local tbl = string.splitNSep(data.conf_k5, "|;")
        for k, v in ipairs(tbl) do
            local q_d = {
                qid = atoi(v[1]),
                formulaNum = formulaNum,
                proficiency = proficiency,
                unlockNum = atoi(v[2]),
                unlockProficiency = atoi(v[3]),
                queue = {},
            }
            self.queue[k] = q_d
        end
    end
    if data.queue then
        for k, v in ipairs (data.queue) do
            self.queue[atoi(v.qid)].queue = v
        end
    end
    if data.conf_k3 then
        self.confMaxDecomposeNum = tonumber(data.conf_k3)
    end
end

function AlchemyWorkShopModel:getProduceData()
    local produceData = {}
    if not table.isNilOrEmpty(self.queue) then
        local t_d = {}
        for k, v in ipairs (self.queue) do
            t_d.cellType = 0
            if k % 2 == 0 then
                t_d.d_2 = v
                table.insert(produceData, t_d)
                t_d = {}
            else
                t_d.d_1 = v
                if k == #self.queue then
                    table.insert(produceData, t_d)
                    t_d = {}
                end
            end
        end
        -- 炉渣
        t_d.cellType = 1
        t_d.extraRewards = self.extraRewards or ""
        table.insert(produceData, t_d)
    end
    return produceData
end

function AlchemyWorkShopModel:resetData()
    self.formulaData = nil
end

function AlchemyWorkShopModel:getFormulaData()
    return self.formulaData
end

function AlchemyWorkShopModel:getFormulaConfigById(formulaId)
    local formulaConfig = self:getAllFormulaConfig()
    return  formulaConfig[formulaId] or {}
end

function AlchemyWorkShopModel:getAllFormulaConfig()
    if not self.formulaConfig then
        self.formulaConfig = luaXmlController:getGroupByKey("luaxml_alchemy_workshop_formula")
    end
    return  self.formulaConfig or {}
end

function AlchemyWorkShopModel:getAllIllustratedData()
    local all_data = {}
    local formulaConfig = luaXmlController:getCloneLuaXml(self:getAllFormulaConfig())
    for k, v in pairs(formulaConfig) do
        local tmp = {
            info = v,
            itemId = string.split(v.activations, ";")[1],
            state = "0",
        }
        tmp.num = utils.getItemNum(tmp.itemId)
        for key, value in ipairs(self.formulaData or {}) do
            if v.id == value.formulaId then
                tmp.state = value.state
            end
        end
        table.insert(all_data, tmp)
    end
    table.sort(all_data, function (a,b)
        return atoi(a.info.id) < atoi(b.info.id)
    end)
    return all_data
end

function AlchemyWorkShopModel:getMaxDecomposeNum()
    return self.confMaxDecomposeNum or 10
end

return AlchemyWorkShopModel