local superClass = require("game.activity.GoldBasin.GoldBasinController")
local SingleFestival2019BasinMgr = class("SingleFestival2019BasinMgr",superClass)
--[[
]]

local RefreshSelfKeys = {
    "free",
    "rewards",
    "score",
    "total_gold"
}

local _instance = nil
function SingleFestival2019BasinMgr.getInstance()
    if _instance == nil then
        _instance = SingleFestival2019BasinMgr.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function SingleFestival2019BasinMgr:requestBowlInfo(  )
    utils.requestServer("treasurebowl.data",nil,nil,function ( tbl )
        --utils.dump(tbl,"SingleFestival2019BasinMgr:requestBowlInfo data")
        self.m_curData = tbl
    end)
end

function SingleFestival2019BasinMgr:mergeItemAndSkill( tbl )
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

function SingleFestival2019BasinMgr:requestBowlPray( prayTimes,isFree,from )
    prayTimes = prayTimes or 1
    utils.requestServer("treasurebowl.lottery",
        {{"num",CCInteger:create(prayTimes)},{"useFree",CCBool:create(isFree)}},nil,function ( tbl )
        tbl.m_prayFrom = from

        self:mergeItemAndSkill(tbl)
        self:refreshData(tbl)
        self.m_onBowlPrayEvent:emit(tbl)
        --utils.dump(tbl,"SingleFestival2019BasinMgr:requestBowlPray data")
    end)
end

function SingleFestival2019BasinMgr:requestNafuRecord(  )
    utils.requestServer("treasurebowl.lotteryrecord",nil,nil,function ( tbl )
        if tbl.recordArray then
            table.sort(tbl.recordArray,function ( f,s )
                return tonumber(f.time) > tonumber(s.time)
            end)
        end

        self.m_onNafuRecordEvent:emit(tbl)
        --utils.dump(tbl,"SingleFestival2019BasinMgr:requestNafuRecord data")
    end)
end

local BoxRewardCmd = class("BoxRewardCmd", LuaCommandBase)
function BoxRewardCmd.create(boxIndex)
    local ret = BoxRewardCmd.new()
    ret:initWithName("treasurebowl.acceptboxreward")
    ret:putParam("boxIndex",CCInteger:create(boxIndex))
    return ret
end

function BoxRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        return tbl
    end

    if tbl.infoDic and tbl.infoDic.boxIndex then
        local tIns = SingleFestival2019BasinMgr.getInstance()

        tIns.m_curData = tIns.m_curData or {}
        if string.isNilOrEmpty(tIns.m_curData.processBoxStr) then
            tIns.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
        else
            tIns.m_curData.processBoxStr = string.format("%s;%s",tIns.m_curData.processBoxStr,tbl.infoDic.boxIndex)
        end
    end
    createTableFlyReward(tbl.rewardArray)
    return true
end

function SingleFestival2019BasinMgr:getProgressData()
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        BoxRewardCmd.create(boxInfo._boxIndex__):send()
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end

function SingleFestival2019BasinMgr:showNaFuCongra( res )
    local view = Drequire("game.activity.GoldBasin.NaFuCongra"):create(res,self)
    view.ui.m_titleTxt:setString(getLang("137452"))
    PopupViewController:addPopupView(view)
end

function SingleFestival2019BasinMgr:showRateHelp( res )
    assert(self.m_curData,"no self.m_curData")
    local view = Drequire("game.activity.GoldBasin.BasinRateView"):create(self.m_curData)
    PopupViewController:addPopupView(view)
end

function SingleFestival2019BasinMgr:showGoldBasinRewardPreview( data )
    local view = Drequire("game.activity.GoldBasin.GoldBasinRewardPreview"):create(data,self)
    PopupViewController:addPopupInView(view)
end

function SingleFestival2019BasinMgr:isEnableNpc(  )
    return false
end

function SingleFestival2019BasinMgr:isOpen(  )
    return require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance():isOpen()
end

return SingleFestival2019BasinMgr