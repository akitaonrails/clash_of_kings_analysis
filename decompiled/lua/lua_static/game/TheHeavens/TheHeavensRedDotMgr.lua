-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07

local superClass = require("game.RedDotMgr.RedDotMgr")
local TheHeavensRedDotMgr = class("TheHeavensRedDotMgr",superClass)

local TaskRwd_cmd = "heaven.task.info"

local _instances = nil
function TheHeavensRedDotMgr.getInstance()
    if _instances == nil then
        _instances = TheHeavensRedDotMgr.new("heaven")
        guiCommonGlobal.controllerAutoPurge(_instances)
    end
    return _instances
end

function TheHeavensRedDotMgr:reset(  )
    superClass.reset(self)
    
    self.m_data = {}
    self.thCtrl = nil
    self.m_dotKeys = {"_heavenRdLvl", "_heavenRdRwd", "_heavenRdTask"}
end

function TheHeavensRedDotMgr:getMainCtrl(  )
    self.thCtrl = self.thCtrl or require("game.TheHeavens.TheHeavensController").getInstance()
    return self.thCtrl
end

function TheHeavensRedDotMgr:getDotKeys(  )
    return self.m_dotKeys
end

function TheHeavensRedDotMgr:_heavenRdLvl(  )
    local tbl = self.m_data[self:getInfoCmd()]

    if tbl then
        local flag = tonumber(tbl.exploreLv) < self:getMainCtrl().maxLevel and tonumber(tbl.curCrystal) >= tonumber(tbl.needCrystal) and tonumber(tbl.curPower) >= tonumber(tbl.needPower)
        return flag and 1 or 0
    end
    return 0
end

function TheHeavensRedDotMgr:_heavenRdRwd(  )
    local tbl = self.m_data[self:getInfoCmd()]
    local exploreStatus = self:getMainCtrl():isUIV2NewOpen() and tbl.state or tbl.exploreStatus
    return tbl and exploreStatus == "2" and 1 or 0
end

function TheHeavensRedDotMgr:_heavenRdTask(  )
    local tbl = self.m_data[TaskRwd_cmd]
    local count = self:getMainCtrl():checkTaskRed(tbl)
    return count
end

function TheHeavensRedDotMgr:_checkActHasRedDots( actIds )
    for _,v in ipairs(actIds) do
        local red_cnt = self[v](self)
        if red_cnt > 0 then
            self:addDot(v, true)
        end
    end
end

function TheHeavensRedDotMgr:checkActHasRedDots(  )
    local actIds = self:getDotKeys()
    if table.isNilOrEmpty( self.m_data ) then
        self:getMainCtrl():requestTheHeavensInfoData(function (tbl)
            utils.requestServer(TaskRwd_cmd, nil, nil, function (tbl)
                self.m_data[TaskRwd_cmd] = tbl
                self:_checkActHasRedDots(actIds)
            end)
        end)
    else
        self:_checkActHasRedDots( actIds )
    end
end

function TheHeavensRedDotMgr:cleanRedDotArr(  )
    self.m_redDotArr = {}
end

function TheHeavensRedDotMgr:syncData( key, tbl )
    if key ~= self:getInfoCmd() and key ~= TaskRwd_cmd then
        return
    end

    self.m_data[key] = tbl
    self:checkActHasRedDots()
end

function TheHeavensRedDotMgr:getInfoCmd()
    local infocmd = self:getMainCtrl():isUIV2NewOpen() and "newHeaven.info" or "heaven.info"
    return infocmd
end

return TheHeavensRedDotMgr