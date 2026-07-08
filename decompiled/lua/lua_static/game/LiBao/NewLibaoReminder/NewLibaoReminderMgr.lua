-- @Author:fenghaibin 
-- @Date: 2021-09-23
-- @Description: 新上礼包提示 信息管理类
local NewLibaoReminderMgr = class("NewLibaoReminderMgr")
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local SaveKeyNewLibao = "savekey_nlb_reminder"
local SaveKeyNewUpdate = "savekey_nlb_new_update"
local _instance = nil
function NewLibaoReminderMgr.getInstance()
    if not _instance then 
        _instance = NewLibaoReminderMgr.new() 
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function NewLibaoReminderMgr:purge()
    self.m_curData = nil
end

function NewLibaoReminderMgr:getEvent(name)
    local _ev = self[name]
    if not _ev then
        _ev = utils.getEventClass():create()
        self[name] = _ev
    end
    return _ev
end

function NewLibaoReminderMgr:isOpen()
    return CCCommonUtilsForLua:isFunOpenByKey('new_libao_reminder')
    -- return true
end

function NewLibaoReminderMgr:reqData( )

    if isCrossServerNow() then
		
		return
	end
    if CCCommonUtilsForLua:isFunOpenByKey('daily_free_libao') then
        utils.requestServer("castle.free.info",nil,nil,function ( tbl )
            self.m_curData = tbl
            self:getEvent('resetNewUpdate'):emit()
        end )
    end
end

function NewLibaoReminderMgr:reqFreeReward( )
    utils.requestServer("castle.free.reward",nil,nil,function ( tbl )
        createTableFlyReward(tbl.rewardArray)
        self.m_curData.nextFreeTime = tbl.nextFreeTime
        self:getEvent('resetNewUpdate'):emit()
    end)
end

function NewLibaoReminderMgr:getNextFreeTime()
    return self.m_curData and atoi(self.m_curData.nextFreeTime)/1000 or 0
end

function NewLibaoReminderMgr:isCanGetFreeRwd()
    local freeTime = self:getNextFreeTime()
    if freeTime == 0 then
        return false
    end
    local curTime = getTimeStamp()
    return curTime > freeTime
end

function NewLibaoReminderMgr:updateLibaoLocalData( )
    local libaoList = ModifyLibaoMgrInst:getTabShowTypeBySort()
    if table.isNilOrEmpty(libaoList) or table.isNilOrEmpty(libaoList[1]) then
        return
    end
    self.goldItemList = libaoList[1]
    local mineUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local saveUpdateKey = table.concat({mineUid,SaveKeyNewUpdate})
    local saveValueOri = cc.UserDefault:getInstance():getIntegerForKey(saveUpdateKey, 0)
    self.m_newUpdateLibao = saveValueOri == 1
    for _,itemData in ipairs(self.goldItemList) do
        local libaoId = itemData.id
        -- 此处+1是为了兼容start为空的礼包
        local libaoTime = math.round(atoi(itemData['start']) / 1000) + 1
        local saveKey = table.concat({mineUid,SaveKeyNewLibao,libaoId})
        local lastMarkTime = cc.UserDefault:getInstance():getIntegerForKey(saveKey, 0)
        if libaoTime > lastMarkTime then
            self.m_newUpdateLibao = true
            cc.UserDefault:getInstance():setIntegerForKey(saveKey, libaoTime)
        end
    end
    -- self.m_newUpdateLibao = true
    if self.m_newUpdateLibao ~= (saveValueOri == 1) then
        self:saveNewUpdateLibao()
    end
end

function NewLibaoReminderMgr:checkNewUpdateLibao()
    return self.m_newUpdateLibao
end

function NewLibaoReminderMgr:resetNewUpdateLibao()
    if self.m_newUpdateLibao then
        self.m_newUpdateLibao = nil
        self:saveNewUpdateLibao()
        self:getEvent('resetNewUpdate'):emit()
    end
end

function NewLibaoReminderMgr:saveNewUpdateLibao()
    local mineUid = GlobalData:call("getPlayerInfo"):getProperty("uid")
    local saveUpdateKey = table.concat({mineUid,SaveKeyNewUpdate})
    local saveValue = self.m_newUpdateLibao and 1 or 0
    cc.UserDefault:getInstance():setIntegerForKey(saveUpdateKey, saveValue)
end

return NewLibaoReminderMgr