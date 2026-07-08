-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼控制类

local superClass = require("game.controller.KpiActMgr")
local ChristmasGiftMgr = class("ChristmasGiftMgr",superClass)

local _instance = nil
function ChristmasGiftMgr.getInstance()
    if _instance == nil then
        _instance = ChristmasGiftMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function ChristmasGiftMgr:ctor()
    superClass.ctor(self,"57584","ChristmasGift_face","chrismas_vow")
end

function ChristmasGiftMgr:getRefreshViewEvent()
    local refrehViewEvent = self.m_refrehViewEvent
    if not refrehViewEvent then
        refrehViewEvent = utils.getEventClass():create()
        self.m_refrehViewEvent = refrehViewEvent
    end
    return refrehViewEvent
end

function ChristmasGiftMgr:getBowlPrayEvent(  )
    local onBowlPrayEvent = self.m_onBowlPrayEvent
    if not onBowlPrayEvent then
        onBowlPrayEvent = utils.getEventClass():create()
        self.m_onBowlPrayEvent = onBowlPrayEvent
    end
    return onBowlPrayEvent
end

function ChristmasGiftMgr:getRefreshBasinEvent()
    local refrehBasinEvent = self.m_refrehBasinEvent
    if not refrehBasinEvent then
        refrehBasinEvent = utils.getEventClass():create()
        self.m_refrehBasinEvent = refrehBasinEvent
    end
    return refrehBasinEvent
end

function ChristmasGiftMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function ChristmasGiftMgr:reqData( uuid )
    if isCrossServerNow() then return end
    utils.requestServer("christmasVow.data",
    uuid and {{"aggUUid",CCString:create(uuid)}} or nil,nil,function ( tbl )
        self.m_curData = tbl
        local isShow = self:canFreeeLottery()
        self:showRedDot(isShow)
        self:getRefreshViewEvent():emit(tbl)
    end)
end

function ChristmasGiftMgr:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    utils.requestServer("christmasVow.lottery",
        {{"num",CCInteger:create(prayTimes)},{"useFree",CCBool:create(isFree)}},nil,function ( tbl )
        tbl.m_prayFrom = from
        self:mergeItemAndSkill(tbl)
        self:refreshData(tbl)
        local isShow = self:canFreeeLottery()
        self:showRedDot(isShow)
        self:getBowlPrayEvent():emit(tbl)
    end)
end

function ChristmasGiftMgr:reqBless( itemId, userVow )
    utils.requestServer("christmasVow.vow",
    {{"itemId",CCString:create(itemId)},{"userVow",CCString:create(userVow)}},nil,function ( tbl )
        if tbl and tbl.result == '1' then
            self.m_curData.itemId = itemId
            self.m_curData.userVow = userVow
            if CCCommonUtilsForLua:isFunOpenByKey("chrismas_show_open") then
                local usrUid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
                local usrName = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name")
                local vowData = {
                    uid = usrUid,
                    name = usrName,
                    vow = userVow,
                    time = tostring(getTimeStamp()),
                }
                self.m_curData.vowArray = self.m_curData.vowArray or {}
                table.insert(self.m_curData.vowArray, 1, vowData)
            end
            self:getReBlessTxtEvent():emit(self.m_curData)
        end
    end)
end

function ChristmasGiftMgr:reqScore( type )
    utils.requestServer("christmasVow.reward",
    {{"type",CCInteger:create(type)}},nil,function ( tbl )
        self.m_curData.score = tbl.score
        if type == '0' then
            self.m_curData.isShare = '1'
        else
            self.m_curData.isShow = '1'
        end
        self:getReBlessViewEvent():emit(self.m_curData)
    end)
end

function ChristmasGiftMgr:reqPushMsg( isPushDialog )
    utils.requestServer("christmasVow.setUp",
    {{"isPushDialog",CCInteger:create(isPushDialog)}},nil,function ( tbl )
        self.m_curData.isPushDialog = tbl.result
        self:getRefreshBasinEvent():emit(self.m_curData)
    end)
end

function ChristmasGiftMgr:reqRewardAgg( uuid )
    utils.requestServer("christmasVow.rewardAgg",
    uuid and {{"aggUUid",CCString:create(uuid)}} or nil,nil,function ( tbl )
        self.m_curData.agg = tbl.agg
        self.m_curData.otherAggNum = tbl.otherAggNum
        self.m_curData.otherAggMax = tbl.otherAggMax
        self.m_curData.score = tbl.score

        local itemId = self:getAggItemId()
        if itemId then
            local rewardArr = {}
            local t = {}
            t.type = "7" -- R_GOODS
            t.value = {}
            t.value.rewardAdd = '1'
            t.value.itemId = itemId
            table.insert(rewardArr, t)
            local rwdArr = luaToArray(rewardArr)
            PortActController:call("flyReward", rwdArr, true)
        end
        self:clearAllyAggParam()
        self:getReBlessTxtEvent():emit(self.m_curData)
    end)
end

function ChristmasGiftMgr:getChatAllyAggKey(  )
    return "ChristmasAgg"
end

-- 2019新版聊天消息回调
function ChristmasGiftMgr:handleClickMessage( pData )
    self:clearAllyAggParam()
    local allyAggKey = pData.key
    if allyAggKey then
        if isCrossServerNow() then
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("610002"))
        elseif allyAggKey == self:getChatAllyAggKey() then
            self.m_allyAggParam = pData
            self:showView(2)
        end
    end
end

function ChristmasGiftMgr:clearAllyAggParam(  )
    self.m_allyAggParam = nil
end

function ChristmasGiftMgr:getAllyAggParam(  )
    return self.m_allyAggParam
end

function ChristmasGiftMgr:getLibaoShowType(  )
    return "301"
end

function ChristmasGiftMgr:mergeItemAndSkill( tbl )
    if not table.isNilOrEmpty( tbl.skillArray) then
        for _,v in ipairs(tbl.skillArray) do
            local t = {}
            for k1,v1 in pairs(v) do
                t[k1] = v1
            end
            t.itemId = v.skillId
            t.addCount = v.num
            table.insert(tbl.itemArray,t)
        end
    end
end

function ChristmasGiftMgr:tryPray( coinNum,prayNum,costCoin,from )
    if coinNum == 0 then
        self:requestBowlPray(prayNum,not costCoin,from)
        return true
    else
        local _,mygold = utils.getItemNameByItemId(self:getTicketId())
        mygold = mygold and mygold:call("getCNT") or 0
        if mygold >= coinNum  then
            self:requestBowlPray(prayNum,false,from)
            return true
        else
            CCCommonUtilsForLua:call("flyHint", "", "",getLang('9711429')) -- 9711429=道具不足
            self:getEvent('resetTabView'):emit()
        end
    end
    return false
end

function ChristmasGiftMgr:getTicketId(  )
    local t_str = self:getCurrentData("ticketId")
    return t_str and tonumber(t_str)
end

function ChristmasGiftMgr:getCurrentData( key )
    if key then
        return self.m_curData and self.m_curData[key]
    end
    return self.m_curData
end

function ChristmasGiftMgr:refreshData(res)
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    self.m_curData = self.m_curData or {}
    for k,v in pairs(res) do
        self.m_curData[k] = v
    end
    if res.newProcess then
        self.m_curData.process = res.newProcess
    end
end

function ChristmasGiftMgr:getReBlessViewEvent()
    local reBlessViewEvent = self.m_reBlessViewEvent
    if not reBlessViewEvent then
        reBlessViewEvent = utils.getEventClass():create()
        self.m_reBlessViewEvent = reBlessViewEvent
    end
    return reBlessViewEvent
end

function ChristmasGiftMgr:getReBlessTxtEvent()
    local reBlessTxtEvent = self.m_reBlessTxtEvent
    if not reBlessTxtEvent then
        reBlessTxtEvent = utils.getEventClass():create()
        self.m_reBlessTxtEvent = reBlessTxtEvent
    end
    return reBlessTxtEvent
end

function ChristmasGiftMgr:showView( tab_idx )
	local view = nil
	if self:isOpen() and not isCrossServerNow() then
        if self:isResReady(  ) then
            view = Drequire("game.activity.ChristmasGift.ChristmasGiftView"):create(tab_idx)
            PopupViewController:addPopupInView(view)
        else
            self:getResNoticer():showNotice()
        end
	end
	return view
end

function ChristmasGiftMgr:isActivityOpenWithTime(  )
    local act_end_time = self.m_act_end_time
    local act_open_flag = self.m_act_open_flag
    if act_end_time == nil then
        act_open_flag,act_end_time = ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
        self.m_act_end_time = act_end_time
        self.m_act_open_flag = act_open_flag
    end
    return act_open_flag,act_end_time
end

function ChristmasGiftMgr:getLocalData(  )
    local tabTextTbl = {}
    local tabTextStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self:getActId(), "page_text")
    if not string.isNilOrEmpty(tabTextStr) then
        local text_tbl = string.split(tabTextStr, "|")
        for k,v in ipairs(text_tbl) do
            tabTextTbl[k] = v
        end
    end
    return tabTextTbl, self:getActId()
end

function ChristmasGiftMgr:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res,self)
    view.ui.m_titleTxt:setString(getLang("137452"))
    view.ui.m_congraYou:setString('')
    PopupViewController:addPopupView(view)
end

function ChristmasGiftMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("christmasVow.acceptboxreward",
        {{"boxIndex",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            if tbl.infoDic and tbl.infoDic.boxIndex then
                self.m_curData = self.m_curData or {}
                if string.isNilOrEmpty(self.m_curData.processBoxStr) then
                    self.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
                else
                    self.m_curData.processBoxStr = string.format("%s;%s",self.m_curData.processBoxStr,tbl.infoDic.boxIndex)
                end
            end
            createTableFlyReward(tbl.rewardArray)
        end)
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

function ChristmasGiftMgr:getItemInBasin(  )
    local t = self.m_itemInBasin
    if not t then
        t = CCCommonUtilsForLua:getGroupByKey("christmas_gift_gamble") or {}
        self.m_itemInBasin = t
    end
    local t_data = self.m_curData.goodsArray
    for _,v in ipairs(t_data) do
        local ld_info = table.find(t, function (cur)
            return cur.goods_id == v.goodsId and cur.goods_num == v.goodsNum
        end)
        if ld_info then
            for k1,v1 in pairs(ld_info) do
                v[k1] = v1
            end
        end
    end
    return t_data
end

function ChristmasGiftMgr:getRedDotCount(  )
    if not self.m_curData then
        self:reqData()
        return 0
    else
        local tn = self:canFreeeLottery() and 1 or 0
        return tn
    end
end

function ChristmasGiftMgr:canFreeeLottery()
	if self.m_curData then
		local curTime = getTimeStamp()
		local nextFreeTime = tonumber(self.m_curData.nextFreeTime) / 1000
		if curTime > nextFreeTime then
			return true
		end
	end
	return false
end

function ChristmasGiftMgr:showRedDot( isShow )
	if self.m_redDotShow == isShow then
		return
	end

	self.m_redDotShow = isShow
	if isShow then
		self:addDotAfterCheck()
	else
		self:removeDot(true)
	end
end

function ChristmasGiftMgr:getAggItemId()
    return self.m_curData and self.m_curData.aggItem or nil
end

function ChristmasGiftMgr:isBlingItem(itemId, itemNum)
    local itemInBasin = self.m_itemInBasin
    if not table.isNilOrEmpty(itemInBasin) then 
        for k,v in pairs(itemInBasin) do
            if itemId == v.goods_id and itemNum == v.goods_num and v.lighten == '1' then
                return true
            end
        end
    end
    return false
end

return ChristmasGiftMgr
