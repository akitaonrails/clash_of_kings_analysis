local superClass = require("game.controller.KpiActMgr")
local ScratchCardMgr = class("ScratchCardMgr",superClass)

local ccud = cc.UserDefault:getInstance()
local UDScratchCardHasNoAniKey = "ScratchCardHasNoAni"

local ScratchCardType = {
	NORMAL = "0",   --普通倍数
	MULTIPLE = "1", --倍数 
    DIAMOND = "2",  --钻石
}

local ScratchResultType = {
	NORMAL = 0,         --普通
	MIDLLEREWARD = 1,   --中级 
    BIGREWARD = 2,      --超级
}

local _instance = nil
function ScratchCardMgr.getInstance()
    if _instance == nil then
        _instance = ScratchCardMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ScratchCardMgr:ctor()
    superClass.ctor(self,"57709","57709_face","scrape_happy")
    CCLoadSprite:call("loadDynamicResourceByName", "57709_face_2")
    self.notAni = ccud:getIntegerForKey(UDScratchCardHasNoAniKey, 0)
end

function ScratchCardMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function ScratchCardMgr:showView( )
    if not self:isOpen() then
		return
	end
    if self:isResReady() and CCLoadSprite:call("loadDynamicResourceByName", "57709_face_2") then
        local view = Drequire("game.activity.ScratchCard.ScratchCardView"):create()
        PopupViewController:addPopupInView(view)
    else
        self:getResNoticer():showNotice()
    end
end

function ScratchCardMgr:getResNoticer(  )
    local noticer = self.m_noticer
    if not noticer then
        noticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_noticer = noticer
    end
    return noticer
end

function ScratchCardMgr:reqData()
    utils.requestServer("scrapeHappy.data",nil,nil,function ( tbl )
        -- dump(tbl, "scrapeHappy.data tbl") 
        self.infoData = tbl
        self:setTicketData(tbl)
        self:getEvent('refreshViewEvent'):emit(tbl)
    end)
end

-- type	 int	0单刮; 1一键刮 倍数需要手动 2手动刮不发奖
-- index int	对应card的索引 单刮才需要传
function ScratchCardMgr:reqScratch(type, index)
    local params = {{"type",CCInteger:create(type)}}
    if index then
        params = {{"type",CCInteger:create(type)},{"index",CCInteger:create(index)}}
    end
    -- dump(params, "reqScratch params")
    utils.requestServer("scrapeHappy.scrape",params,nil,function ( tbl )
        -- dump(tbl, "scrapeHappy.scrape tbl")
        self:updateOneTicketData(tbl)
        self:getEvent('scratchBackOne'):emit(tbl)
    end)
end

-- 连刮
function ScratchCardMgr:reqScratchTen()
    utils.requestServer("scrapeHappy.scrapeTen",params,nil,function ( tbl )
        dump(tbl, "scrapeHappy.scrapeTen tbl")
        self:getEvent('scrapeTenBack'):emit(tbl)
    end)
end

-- 获取上一次记录
function ScratchCardMgr:reqRecordData()
    utils.requestServer("scrapeHappy.last",nil,nil,function ( tbl )
        self.recordData = tbl
        self:getEvent('onRecordBack'):emit()
    end)
end

-- 手动刮领奖
function ScratchCardMgr:reqScratchTcReward()
    utils.requestServer("scrapeHappy.reward",nil,nil,function ( tbl )
        -- dump(tbl, "scrapeHappy.reward tbl") 
        self:updateOneTicketData(tbl)
        self:getEvent('scrapeTcRewardBack'):emit(tbl)
    end)
end

-- 推送超级大奖
function ScratchCardMgr:onBigRewardNotice(tbl)
    self:getEvent('refreshMarquee'):emit(tbl)
end

function ScratchCardMgr:getData()
    return self.infoData or {}
end

function ScratchCardMgr:getRecordData()
    return self.recordData or {}
end

function ScratchCardMgr:getHasAni()
    return self.notAni ~= 1
end

function ScratchCardMgr:setHasAni(has) -- 0 默认没跳过;  1 跳过
    self.notAni = has and 0 or 1
    ccud:setIntegerForKey(UDScratchCardHasNoAniKey, self.notAni)
    ccud:flush()
end

function ScratchCardMgr:getRewarResult(ticket)
    if table.isNilOrEmpty(ticket) then return -1 end
    local colCount = 4
    local area = ticket.area
	local colIdx = 1
	local isNormalType = true
	local isBigRewardTbl = {}
	local sameType = true
    for index = 1, #area do
        local areaData = area[index]
        if areaData.isScrape == "0" then
            return -1
        end
		if areaData.type ~= "0" then
			isNormalType = false
		end
		local areaIdx = tonumber(areaData.index) + 1
		local _cType = area[(colIdx-1)*colCount+1].type 
        if areaIdx < colIdx * colCount then
			if areaData.type ~= _cType then
				sameType = false
			end
        end
		if index % colCount == 0 then
			if sameType and _cType == ScratchCardType.DIAMOND then
				isBigRewardTbl[colIdx] = true
			end
            colIdx = colIdx + 1
			sameType = true
        end
    end
	-- dump(isBigRewardTbl, "isBigRewardTbl..")
	if #isBigRewardTbl > 0 then
		return ScratchResultType.BIGREWARD
	else
		return isNormalType and ScratchResultType.NORMAL or ScratchResultType.MIDLLEREWARD
	end
end

function ScratchCardMgr:setBigMultiple(bigMultiple)
    self.bigMultiple = bigMultiple
end

function ScratchCardMgr:getBigMultiple(bigMultiple)
    return self.bigMultiple
end

function ScratchCardMgr:getTotalCount(area)
	if table.isNilOrEmpty(area) then
		return
	end
	local totalCount = 0
	local colCount = 4
	local colIdx = 1
	local _cmulValue = 1
	for index = 1, #area do
        local areaData = area[index]
		local areaIdx = tonumber(areaData.index) + 1
        if areaIdx < colIdx * colCount then
			_cmulValue = _cmulValue * areaData.multiple
        end
		if index % colCount == 0 then
			_cmulValue = _cmulValue * areaData.multiple
			totalCount = totalCount + _cmulValue
            colIdx = colIdx + 1
			_cmulValue = 1
        end
    end

	return totalCount
end

function ScratchCardMgr:updateOneTicketData(tbl)
    if not string.isNilOrEmpty(tbl.ticket) then
        self.ticketData.ticket = tbl.ticket
    end
    if not string.isNilOrEmpty(tbl.freeNum) then
        self.ticketData.freeNum = tbl.freeNum
    end
    if not string.isNilOrEmpty(tbl.type) then
        self.ticketData.type = tbl.type
    end
    if not string.isNilOrEmpty(tbl.index) then
        self.ticketData.index= tbl.index
    end
    if not string.isNilOrEmpty(tbl.goodsObj) then
        self.ticketData.goodsObj= tbl.goodsObj
    end
    -- dump(self.ticketData, "updateInfoData scrapeHappy.data tbl-----end")
end

function ScratchCardMgr:getTicketData()
    return self.ticketData or {}
end

function ScratchCardMgr:setTicketData(ticketData)
    self.ticketData = ticketData
end

return ScratchCardMgr
