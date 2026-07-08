
local CulturalBasinMgr = class("CulturalBasinMgr")
local _instance = nil
function CulturalBasinMgr.getInstance()
    if _instance == nil then
        _instance = CulturalBasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function CulturalBasinMgr:getActId()
    return "57634"
end


function CulturalBasinMgr:requestBowlInfo(  )
    utils.requestServer("festivalview.data1",{{"activityId", CCString:create(self:getActId())}},nil,function ( tbl )
        self.m_curData = tbl
        self:getInitEvent():emit(tbl)
    end)
end

function CulturalBasinMgr:getCurrentData( key )
    if key then
        return self.m_curData and self.m_curData[key]
    end
    return self.m_curData
end

function CulturalBasinMgr:getTicketId(  )
    local t_str = self:getCurrentData("ticketId")
    return t_str and tonumber(t_str)
end


function CulturalBasinMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData( self.m_curData, self.m_curData.score, function ( boxInfo )
        utils.requestServer("festivalview.reward",
        {
            {"activityId",CCString:create(self:getActId())},
            {"boxIndex",CCInteger:create(boxInfo._boxIndex__)}
        },nil,function ( tbl )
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



function CulturalBasinMgr:tryPray( coinNum, prayNum, costCoin,from )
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
        end
    end
    return false
end


function CulturalBasinMgr:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    utils.requestServer("festivalview.random",
        {
            {"activityId", CCString:create(self:getActId())},
            {"num",CCInteger:create(prayTimes)},
            {"useFree",CCBool:create(isFree)}
        
        },nil,function ( tbl )
        tbl.m_prayFrom = from
        self:mergeItemAndSkill(tbl)
        self:refreshData(tbl)
        local isShow = self:canFreeeLottery()
        self:showRedDot(isShow)
        self:getBowlPrayEvent():emit(tbl)
    end)
end


function CulturalBasinMgr:mergeItemAndSkill( tbl )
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

function CulturalBasinMgr:refreshData(res)
    if table.isNilOrEmpty(self.m_curData) then
        return 
    end
    self.m_curData = self.m_curData or {}
    for k,v in pairs(res) do
        self.m_curData[k] = v
    end
    if res.newProcess then
        self.m_curData.score = res.newProcess
    end
end

function CulturalBasinMgr:canFreeeLottery()
	if self.m_curData then
		local curTime = getTimeStamp()
		local nextFreeTime = tonumber(self.m_curData.nextFreeTime) / 1000
		if curTime > nextFreeTime then
			return true
		end
	end
	return false
end


function CulturalBasinMgr:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res,self)
    view.ui.m_titleTxt:setString(getLang("137452"))
    view.ui.m_congraYou:setString('')
    PopupViewController:addPopupView(view)
end


function CulturalBasinMgr:showRedDot( isShow )
	if self.m_redDotShow == isShow then
		return
	end

	-- self.m_redDotShow = isShow
	-- if isShow then
	-- 	self:addDotAfterCheck()
	-- else
	-- 	self:removeDot(true)
	-- end
end


function CulturalBasinMgr:getItemInBasin(  )
    local t = self.m_itemInBasin
    if not t then
        t = CCCommonUtilsForLua:getGroupByKey("choice_carniva_gamble") or {}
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


function CulturalBasinMgr:isActivityOpenWithTime(  )
    local act_end_time = self.m_act_end_time
    local act_open_flag = self.m_act_open_flag
    if act_end_time == nil then
        act_open_flag,act_end_time = ActivityController.getInstance():isActivityOpenWithTime(self:getActId())
        self.m_act_end_time = act_end_time
        self.m_act_open_flag = act_open_flag
    end
    return act_open_flag,act_end_time
end



function CulturalBasinMgr:getBowlPrayEvent(  )
    local onBowlPrayEvent = self.m_onBowlPrayEvent
    if not onBowlPrayEvent then
        onBowlPrayEvent = utils.getEventClass():create()
        self.m_onBowlPrayEvent = onBowlPrayEvent
    end
    return onBowlPrayEvent
end

function CulturalBasinMgr:getInitEvent()
    local initEvent = self.m_InitView
    if not initEvent then
        initEvent = utils.getEventClass():create()
        self.m_InitView = initEvent
    end
    return initEvent
end

function CulturalBasinMgr:getRefreshBasinEvent()
    local refrehBasinEvent = self.m_refrehBasinEvent
    if not refrehBasinEvent then
        refrehBasinEvent = utils.getEventClass():create()
        self.m_refrehBasinEvent = refrehBasinEvent
    end
    return refrehBasinEvent
end


return CulturalBasinMgr