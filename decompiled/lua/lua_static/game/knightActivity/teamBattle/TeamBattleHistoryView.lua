--@Description: 战斗历史界面
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-06-11 14:09:53
local TeamBattleHistoryView = class("TeamBattleHistoryView",PopupBaseView)
local KnightActConstData = Drequire("game.knightActivity.KnightActConstData")
function TeamBattleHistoryView:ctor(controller)
    self.m_controller = controller
    Drequire("game.knightActivity.teamBattle.TeamBattleHistoryView_ui"):create(self)
    self:initView()
end

function TeamBattleHistoryView:initView( )    
    local title = self.m_controller:getObjName()
    self.ui.m_actTitleLbl:setString(title)  
    self.ui.m_pLabelTTF137:setString(getLang("682071"))
    self:loadData()
end

function TeamBattleHistoryView:loadData()
    self.TVData = {}
    local attWinTimes,defWinTimes = 0,0
    local function getPlayerInfoByUid(uid)
        local pInfo = {}
        local p
        for k,v in pairs(self.m_controller._attTeamPlayerList) do
            if v.uid == uid then
               p = v
               break
            end
        end
        for k,v in pairs(self.m_controller._defTeamPlayerList) do
            if v.uid == uid then
               p = v
               break
            end
        end
        pInfo.pic = p.pic
        pInfo.picVer = p.picVer
        pInfo.rankIconName = p.rankIconName
        pInfo.name = p.name
        pInfo.level = p.level
        pInfo.subLevel = p.subLevel
        pInfo.title = p.title
        pInfo.sid = p.sid
        return pInfo
    end

    local function getMVPIndex(rowData)
        local t1 = -1
        local t2 = -1
        local mvp_att = -1
        local mvp_def = -1
        for index, pInfo in ipairs(rowData or {}) do
            local attDmg = atoi(pInfo.attDmg)
            local defDmg = atoi(pInfo.defDmg)
            if t1 < attDmg then
                t1 = attDmg
                mvp_att = index
            end
            if t2 < defDmg then
                t2 = defDmg
                mvp_def = index
            end
        end
        return mvp_att,mvp_def 
    end

    local function resetRoundData(roundData,index)
        if atoi(roundData.attWin) > atoi(roundData.defWin) then
            attWinTimes  = attWinTimes + 1
        else
            defWinTimes = defWinTimes + 1
        end
        local roundCell = self:createRoundInfo(roundData,index)
        table.insert(self.TVData,roundCell)
        local attData = {}
        local defData = {}
        local attMVP,defMVP = getMVPIndex(roundData.rowInfos)
        for k,v in ipairs(roundData.rowInfos) do
            local attInfo = getPlayerInfoByUid(v.attUid)
            local defInfo = getPlayerInfoByUid(v.defUid)
            attInfo.att = v.attAtk
            attInfo.def = v.attDef
            attInfo.pos = k
            attInfo.dmg = v.attDmg
            attInfo.isWin = v.isAtkWin == "1"
            attInfo.isMVP = k == attMVP

            defInfo.att = v.defAtk
            defInfo.def = v.defDef
            defInfo.pos = k
            defInfo.dmg = v.defDmg
            defInfo.isWin = v.isAtkWin == "0"
            defInfo.isMVP = k == defMVP

            if self.m_controller._isSelfAtt then
                table.insert(attData, attInfo)
                table.insert(defData, defInfo)
            else
                table.insert(attData, defInfo)
                table.insert(defData, attInfo)
            end
        end
        for k,v in pairs(attData) do
            table.insert(self.TVData,{type=2,data=v})
        end
        for k,v in pairs(defData) do
            table.insert(self.TVData,{type=3,data=v})
        end
    end
    
    local totalData = self.m_controller._battleResult
   
    for k,v in ipairs(totalData) do
        resetRoundData(v,k)
    end
    local text = self.m_controller._isSelfAtt and attWinTimes..":"..defWinTimes or defWinTimes..":"..attWinTimes
    self.ui.m_roundLbl:setString(text)
    self.ui:setTableViewDataSource("m_tableView",self.TVData)
end

--创建轮次信息
function TeamBattleHistoryView:createRoundInfo(roundData,index)
    local t = {}
    local attWin = atoi(roundData.attWin)
    local defWin = atoi(roundData.defWin)
    t.type = 1
    local totalRound = self.m_controller:getBattleTotalRound()
    local round = ""
    if self.m_controller._isSelfAtt then        
        round = attWin..":"..defWin
    else
        round = defWin..":"..attWin
    end
    t.round = table.concat({"Round",index,"/",totalRound," ",round})
    t.battleIcon = self.m_controller:getk1()
    t.att = getLang("682082")
    t.def = getLang("682083")
    t.pos = getLang("682084")--目标
    t.dmg = getLang("682085")--伤害
    t.result = getLang("682086")--结果
    return t
end


local titleH = 100
local playerH = 80
function TeamBattleHistoryView:cellSizeForTable(tab,idx)
    local data = self.TVData[idx+1]
    if data.type == 1 then
        return 640,titleH
    else
        return 640,playerH
    end
end

function TeamBattleHistoryView:onEnter()
    registerScriptObserver(self,self.gobackBattleView,KnightActConstData.NOTIFI.battleViewUpdate)
end

function TeamBattleHistoryView:onExit()
    unregisterScriptObserver(self,KnightActConstData.NOTIFI.battleViewUpdate)
end

function TeamBattleHistoryView:gobackBattleView()
	PopupViewController:call("goBackPopupView")
end

return TeamBattleHistoryView

