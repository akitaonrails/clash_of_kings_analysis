local AllianceDailyController = class("AllianceDailyController")

local _instance = nil

--------------------------- 获取保存数据 Start ---------------------------
local AllianceDailyGetInfo = class("AllianceDailyGetInfo", LuaCommandBase)
function AllianceDailyGetInfo.create()
    local ret = AllianceDailyGetInfo.new()
    ret:initWithName("al.task.get.published")   -- DAILY_GET
    -- ret:putParam("id", CCInteger:create(heroId))
    return ret
end

function AllianceDailyGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "AllianceDailyGetInfo ~~~~~~~~~~", 10)
    
    AllianceDailyController.getInstance():getDataInfoBack(tbl)
    return true
end
--------------------------- 获取保存数据 End ---------------------------

-- DAILY_GET_SEND "al.task.get.available"
--------------------------- 获取保存数据 Start ---------------------------
local AllianceDailyGetInfo = class("AllianceDailyGetInfo", LuaCommandBase)
function AllianceDailyGetInfo.create()
    local ret = AllianceDailyGetInfo.new()
    ret:initWithName("al.task.get.available")   -- DAILY_GET
    -- ret:putParam("id", CCInteger:create(heroId))
    return ret
end

function AllianceDailyGetInfo:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end
    dump(tbl, "AllianceDailyGetInfo ~~~~~~~~~~", 10)
    
    AllianceDailyController.getInstance():getDataInfoBack(tbl)
    return true
end
--------------------------- 获取保存数据 End ---------------------------
--------------------------- 联盟宝箱数据 End ---------------------------
local AllianceDailyQuestInfo = class("AllianceDailyQuestInfo")
function AllianceDailyQuestInfo:ctor(data)
	-- self.m_id = data.id
	self:update(data)
end

function AllianceDailyQuestInfo:update(data)
	self.m_id = data.taskId or ""
	if self.m_id ~= "" then
		self.m_nameid = CCCommonUtilsForLua:getPropById(self.m_id, "name")
		self.m_name = getLang(self.m_nameid)
		self.m_color = CCCommonUtilsForLua:getPropById(self.m_id, "color")
		self.m_m_description = CCCommonUtilsForLua:getPropById(self.m_id, "m_description")
	end
	-- self.m_item_id = data.item_id or ""
	-- self.m_page = data.page or ""
	-- self.m_onsale = tonumber(data.onsale) or 0   -- 是否上架
	-- self.m_sale_type = data.sale_type or ""
	-- self.m_beginTime = tonumber(data.beginTime) or 0    -- 0为无限制
	-- self.m_endTime = tonumber(data.endTime) or 0 		-- 0为无限制
	-- self.m_total_times = tonumber(data.total_times) or 0
	-- self.m_serverTotalBuy = tonumber(data.serverTotalBuy) or 0
	-- self.m_buy_times = tonumber(data.buy_times) or 0    -- 可购买总次数
	-- self.m_totalBuy = tonumber(data.totalBuy) or 0   	-- 总共购买次数
	-- self.m_buy_times_daily = tonumber(data.buy_times_daily) or 0     -- 每日可购买次数 
	-- self.m_todayBuy = tonumber(data.todayBuy) or 0 		-- 今日购买次数
	-- self.m_sale = data.sale or ""  					-- 是否促销
	-- self.m_value1_type = tonumber(data.value1_type) or 0   -- 货币类型 1:金币，2:联盟贡献, 3:国家贡献，4:荣誉 5:svip点数
	-- self.m_value2_type = tonumber(data.value2_type) or 0
	-- self.m_value1 = tonumber(data.value1) or 0 		--货币价格
	-- self.m_value2 = tonumber(data.value2) or 0
	-- self.m_value1_a = tonumber(data.value1_a) or 0 		-- 原价
	-- self.m_value2_a = tonumber(data.value2_a) or 0
	-- self.m_level = tonumber(data.level) or 0
	-- self.m_castle_level = tonumber(data.castle_level) or 0
	-- self.m_register = tonumber(data.register) or 0
	-- self.m_display = tonumber(data.display) or 0
	-- self.m_value_item = tonumber(data.value_item) or 0
	-- self.m_value_item_num = tonumber(data.value_item_num) or 0

	-- -- svip商店专用
	-- self.m_type2 = tonumber(data.type2) or 0    -- 0 普通物品，1、buff
	-- self.m_svip_shop_level = (data.svip_shop_level) or ""  -- 物品显示等级
	-- self.m_exp = tonumber(data.exp) or 0     -- 购买后可获得的经验
end
--------------------------- 联盟宝箱数据 End ---------------------------

function AllianceDailyController.getInstance()
	if not _instance then
		_instance = AllianceDailyController.new()
	end

	return _instance
end

function AllianceDailyController.purge()
	_instance = nil
end

function AllianceDailyController:ctor()
end

function AllianceDailyController:getAllianceDailyInfo()
	local cmd = AllianceDailyGetInfo.create()
	cmd:send()
end

function AllianceDailyController:getDataInfoBack(info)
	
end

return AllianceDailyController