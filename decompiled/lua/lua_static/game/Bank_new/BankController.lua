BankController = class("BankController")

function checkBankTips()
    return BankController.getInstance():haveCanGet()
end

function checkBankFinanceTips()
    return BankController.getInstance():haveCanGetFinance()
end

local GOLD_INVESTMENT = "1" -- 金币-放在投资界面
local GOLD_FINANCE = "2"    -- 金币-放在理财界面

local _instance = nil

function BankController.getInstance()
    if _instance == nil then
        _instance = BankController.new();
    end
    return _instance;
end

function BankController:initDeposit(dict)
    if dict then
        local deposit = dict:objectForKey("deposit")
        if deposit then
            deposit = tolua.cast(deposit, "CCArray")
            deposit = arrayToLuaTable(deposit)
            if deposit then
                self:setDeposit(deposit)
            end
        end
    end
end

function BankController:ctor()
    self.m_product_list = {}
    self.m_deposit_list = nil
    self.m_save_list = {}
    self.m_geted_list = {}
    self.m_record_list = {}

    self.m_finance_product_list = {}
    self.m_finance_deposit_list = nil
    self.m_finance_save_list = {}
    self.m_finance_geted_list = {}
    self.m_finance_record_list = {}

    self.m_all_product_list = {}
end

function BankController:openBankView(type)	
    local view = Drequire("game.Bank_new.BankView"):create()
    PopupViewController:call("addPopupView", view)
    if nil ~= type and type == 1 then
        view:onBagButtonClick()
    end
end

function BankController:openBankFinanceView(type)	
    local view = Drequire("game.Bank_new.BankFinanceView"):create()
    PopupViewController:call("addPopupView", view)
    if nil ~= type and type == 1 then
        view:onBagButtonClick()
    end
end

function BankController:praseData( dic )
    local dict_lua = dictToLuaTable(dic)
    local list = dict_lua.params.product
    self.m_product_list = {}
    self.m_finance_product_list = {}
    for key, value in ipairs(list or {}) do
        if value ~= nil then
            if (value["currType"] == BankProductType.DIAMOND or value["currType"] == BankProductType.GOODS) then -- 钻石、道具类
                table.insert(self.m_finance_product_list, value)
            else  -- 金币
                if self:isFinanceGold(value["type"]) then -- 金币理财-有活动id，放在理财界面
                    table.insert(self.m_finance_product_list, value)
                else
                    table.insert(self.m_product_list, value)
                end
            end
            self.m_all_product_list[value["type"]] = value
        end
    end
    self:setDeposit(dict_lua.params.deposit)

	-- 解析金币和钻石投资笔数上限
    self.m_curr_type_max = {}
    local str_map = dict_lua.params.currTypeNumMap
    local str_table = string.split(str_map, "|")
    for k, v in pairs(str_table) do
        if v ~= nil then
            local arr = string.split(v, ";")
            self.m_curr_type_max[arr[1]] = tonumber(arr[2])
        end
    end

	-- 解析道具投资笔数上限
    self.m_item_max = {}
    str_map = dict_lua.params.itemIdNumMap
    str_table = string.split(str_map, "|")
    for k, v in pairs(str_table) do
        if v ~= nil then
            local arr = string.split(v, ";")
            self.m_item_max[arr[1]] = tonumber(arr[2])
        end
    end
end

function BankController:setRecordList( record_list )
    self.m_record_list = {}
    self.m_finance_record_list = {}
    if record_list then 
        for k,v in pairs(record_list) do 

            if tonumber(v.operate) == 2 then --2 取
            	local index = #self.m_geted_list
            	if not v.withDrawTime or tonumber(v.withDrawTime) < tonumber(v.startTime) then
            		v.withDrawTime = v.startTime + v.time * 1000 -- 如果结束时间不对，则纠正
            	end

            	table.insert(self.m_geted_list,index,v)
            elseif tonumber(v.operate) == 1 then --1存
            	local index = #self.m_save_list
            	table.insert(self.m_save_list,index,v)

            	if not v.withDrawTime or tonumber(v.withDrawTime) < tonumber(v.startTime) then
            		v.withDrawTime = v.startTime -- 存的结束时间为开始时间
            	end
            end

            local isGold = self:checkProductIsGold(v.type)
            if isGold and not self:isFinanceGold(v.type) then
                table.insert(self.m_record_list, v)
            else
                table.insert(self.m_finance_record_list, v)
            end
        end

        table.sort(self.m_record_list, function ( a,b )
                -- body
                return tonumber(a.withDrawTime) > tonumber(b.withDrawTime)
            end)

        table.sort(self.m_finance_record_list, function ( a,b )
                return tonumber(a.withDrawTime) > tonumber(b.withDrawTime)
            end)
    end
end

function BankController:checkProductIsGold(type)
    if self.m_all_product_list[type] then
        local currType = self.m_all_product_list[type]["currType"]
        if currType == BankProductType.DIAMOND or currType == BankProductType.GOODS then
			return false
		else
			return true
        end
    else
        return true
    end
    return true
end

function BankController:removeDepositByKey( key)
    for k,v in pairs(self.m_deposit_list or {}) do 
        if v.key == key then 
            table.remove(self.m_deposit_list, k)  
        end
    end

    for k,v in pairs(self.m_finance_deposit_list or {}) do 
        if v.key == key then 
            table.remove(self.m_finance_deposit_list, k)  
        end
    end

    -- 更新主城银行建筑弹出气泡
    local scene = ImperialScene:call("getInstance")
    if scene then
        if not self:haveCanGet() then
            scene:call("setNeedRefreshBankIconTips", 0)
        end
        if CCCommonUtilsForLua:isFunOpenByKey("bank_finance_open") then
            scene:refreshBankFinanceTips()
        end
    end

end

 -- 理财-购买数量
 -- 注意：getFinanceCountExceptGoods 不能用于道具类型 BankProductType.GOODS，用getFinanceGoodsCount / getFinanceCountByProductID代替
function BankController:getFinanceCountExceptGoods(currType)
    local count = 0
	for k,v in pairs(self.m_finance_deposit_list or {}) do 
        if self.m_all_product_list[v.type] and self.m_all_product_list[v.type].currType == currType then 
			count = count + 1
        end
	end
	return count
end

function BankController:getFinanceGoodsCount(itemID) -- 不传递itemID，则获取所有道具投资笔数，传入则获取指定id的道具投资笔数
    local count = 0
    for k,v in pairs(self.m_finance_deposit_list or {}) do 
        local product = self.m_all_product_list[v.type]
        if product and product.currType == BankProductType.GOODS then 
			if itemID == nil or (product.currId ~= "" and product.currId == itemID) then
				count = count + 1
			end
        end
	end
	return count
end

function BankController:getFinanceCountByProductID(productID) -- 按理财产品id获取该理财产品投资笔数
    local count = 0
    for k,v in pairs(self.m_finance_deposit_list or {}) do 
        if v and v.type == productID then 
			count = count + 1
        end
	end
	return count
end

function BankController:checkCanInvestGold()
	local count = #(self.m_deposit_list or {}) + self:getFinanceCountExceptGoods(BankProductType.GOLD)
	return count < self.m_curr_type_max[BankProductType.GOLD] -- true 表示还能继续投资；     false 表示不能再投了
end

function BankController:checkCanInvestDiamond()
    local count = self:getFinanceCountExceptGoods(BankProductType.DIAMOND)
	return count < self.m_curr_type_max[BankProductType.DIAMOND] -- true 表示还能继续投资；     false 表示不能再投了
end

function BankController:checkCanInvestGoods(itemID)  -- 只有道具类型（BankProductType.GOODS），需要传递itemID
    local count = self:getFinanceGoodsCount(itemID)
	return count < self.m_item_max[itemID] -- true 表示还能继续投资；     false 表示不能再投了
end

-- function BankController:getFinanceNowCount(finance_type, productID) -- 若为道具理财，按理财产品id计算已投资笔数
--     if finance_type == BankProductType.DIAMOND then
--         return self:getFinanceCountExceptGoods(BankProductType.DIAMOND)
--     elseif finance_type == BankProductType.GOODS then
--         return self:getFinanceCountByProductID(productID)
--     elseif finance_type == BankProductType.GOLD then
--         return self:getFinanceCountExceptGoods(BankProductType.GOLD)
--     else
--         return 0
--     end
-- end

function BankController:getFinanceMaxCount(finance_type, itemID)
    if finance_type == BankProductType.DIAMOND then
        return self.m_curr_type_max[BankProductType.DIAMOND]
    elseif finance_type == BankProductType.GOODS then
        return self.m_item_max[itemID]
    elseif finance_type == BankProductType.GOLD then
        return self.m_curr_type_max[BankProductType.GOLD]
    else
        return 0
    end
end

function BankController:isFinanceGold(productID)
    local gold_subtype = CCCommonUtilsForLua:getPropById(productID, "gold_subtype") -- 根据配置找到具体金币理财类型gold_subtype
    return gold_subtype == GOLD_FINANCE -- 金币理财-有活动id，放在理财界面
end

function BankController:haveCanGet()
    local now_time =  getTimeStamp()
    for k,v in pairs(self.m_deposit_list or {}) do 
        local endTime = v.endTime/1000
        if endTime < now_time then 
            return true
        end
    end
    return false
end

function BankController:haveCanGetFinance()
    local now_time =  getTimeStamp()
    for k,v in pairs(self.m_finance_deposit_list or {}) do 
        local endTime = v.endTime/1000
        if endTime < now_time then 
            return true
        end
    end
    return false
end

function BankController:getRecordList()
    return self.m_record_list
end

function BankController:getFinanceRecordList()
    return self.m_finance_record_list
end

function BankController:refreshDeposit(  )
    if self.m_deposit_list == nil or self.m_finance_deposit_list == nil then 
        local cmd = BankGetDeposit:create()
        cmd:send()
        return true
    end
    return false
end

function BankController:setDeposit(deposit)
    if deposit == nil or #deposit < 1 then
        self.m_deposit_list = deposit
        self.m_finance_deposit_list = deposit
	else
		self.m_deposit_list = {}
		self.m_finance_deposit_list = {}
        for key, value in ipairs(deposit) do
            if value.type ~= nil then -- 银行界面收到数据
                if not self:checkProductIsGold(value.type) then -- 钻石、道具类
                    if self.m_finance_deposit_list == nil then
                        self.m_finance_deposit_list = {}
                    end
                    table.insert(self.m_finance_deposit_list, value)
                else
                    if self:isFinanceGold(value.type) then -- 金币-放在理财界面
                        if self.m_finance_deposit_list == nil then
                            self.m_finance_deposit_list = {}
                        end
                        table.insert(self.m_finance_deposit_list, value)
                    else
                        if self.m_deposit_list == nil then -- 金币-放在原来的投资界面
                            self.m_deposit_list = {}
                        end
                        table.insert(self.m_deposit_list, value)
                    end
                end
            else -- 游戏初始化时收到的数据
                local key = value.key
                if key ~= nil then
                    local key_list = string.split(key, "_") -- 数据没有携带type字段，无法区分类型，需要把key字符串中包含的type信息拆分出来
                    if key_list[2] then -- type信息
                        local currType = CCCommonUtilsForLua:getPropById(key_list[2],"currType") -- 根据配置找到具体理财类型currType
                        if currType == BankProductType.DIAMOND or currType == BankProductType.GOODS then
                            if self.m_finance_deposit_list == nil then
                                self.m_finance_deposit_list = {}
                            end
                            table.insert(self.m_finance_deposit_list, value)
                        else
                            if self:isFinanceGold(key_list[2]) then -- 金币-放在理财界面
                                if self.m_finance_deposit_list == nil then
                                    self.m_finance_deposit_list = {}
                                end
                                table.insert(self.m_finance_deposit_list, value)
                            else
                                if self.m_deposit_list == nil then -- 金币-放在原来的投资界面
                                    self.m_deposit_list = {}
                                end
                                table.insert(self.m_deposit_list, value)
                            end
                        end
                    end
                end
            end
        end
        if self.m_deposit_list then
            table.sort(self.m_deposit_list,sortData)
        end
        if self.m_finance_deposit_list then
            table.sort(self.m_finance_deposit_list,sortData)
        end
    end
end

function  sortData( cell_a,cell_b)
    local sa = tonumber(cell_a.endTime)
    local sb = tonumber(cell_b.endTime)
    return sa > sb 
end

return BankController
