-- s11对战列表单格元
local DragonBattleS11FightCell = class("DragonBattleS11FightCell", function()
    return cc.Layer:create()
end)

function DragonBattleS11FightCell:create()
    local view = DragonBattleS11FightCell.new()
    Drequire("game.dragonBattle.S11.DragonBattleS11FightCell_ui"):create(view, 0)
    view:initView()
    return view
end

function DragonBattleS11FightCell:initView()
    self.dbs8Ctrl = require("game.dragonBattle.S8.DragonBattleS8Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    return true
end

function DragonBattleS11FightCell:refreshCell(data, idx)
	self.data = data
	self.idx = idx

    self.time = tonumber(self.data.fightTime)
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.time/1000), CCCommonUtilsForLua:call("timeStampToHour", self.time/1000) )
    self.ui.m_timeTxt:setString(timeStr)
    local showScore = not string.isNilOrEmpty(self.data.realRobNum)
    self.ui.m_warDetail:setVisible(showScore)
    local champion = self.data.sessionType ~= "0" and 1 or 0
    showScore = showScore and champion == 1

    self.myAllianceId = PlayerInfoController:getAllianceId()
    local teams = self.data.teams or {}
    for index = 1, #teams do
        local teamData = teams[index]
        local showIdx = index
        if not string.isNilOrEmpty(self.myAllianceId) then 
            showIdx = self.myAllianceId == teamData.allianceId and 1 or 2
        end
        self.ui["m_score"..showIdx]:setVisible(showScore)
        if showScore then
            -- self.ui["m_sprItem"..showIdx]
            local scorePreStr = teamData.isWin == "1" and "+" or "-"
            self.ui["m_scoreTxt"..showIdx]:setString(scorePreStr..self.data.realRobNum)
        end
        self.ui["m_alliance"..showIdx]:setString(teamData.abbr) 
        self.ui["m_kingdom"..showIdx]:setString(string.format("#%s", teamData.serverId)) 
        self.dbs8Ctrl:setAllianceFlag(teamData.icon, self.ui["m_flagNode"..showIdx], 100)

        if string.isNilOrEmpty(teamData.camp) == false and showIdx == 1 then
            local picIcon = ""
            if champion == 1 then
                picIcon = teamData.camp == "0" and "DBS11_vs_banner04.png" or "DBS11_vs_banner03.png"
            else
                picIcon = teamData.camp == "0" and "DBS11_vs_banner02.png" or "DBS11_vs_banner01.png"
            end
            local sf = utils.getSafeSpriteFrame(picIcon, "DBS11_vs_banner01.png")
            self.ui.m_sprBg:setSpriteFrame(sf)
        end
        local showWinLose = false
        if string.isNilOrEmpty(teamData.isWin) == false and showIdx == 1 then
            showWinLose = true
            local picIconWinLose = teamData.isWin == "1" and "DBS11_vs_win.png" or "DBS11_vs_lose.png"
            local sf = utils.getSafeSpriteFrame(picIconWinLose, "DBS11_vs_win.png")
            if sf then self.ui["m_winLoseSpr"..showIdx]:setSpriteFrame(sf) end
        end
        self.ui["m_winLoseSpr"..showIdx]:setVisible(showWinLose) 
    end

    self:addSpineAni(data)
end

function DragonBattleS11FightCell:onClickDetailBtn()
    local view = Drequire("game.dragonBattle.S11.DragonBattleS11FightDetailView"):create(self.data)
	PopupViewController:addPopupView(view)
end

function DragonBattleS11FightCell:onClickInfo(pSender, event)
    if string.isNilOrEmpty(self.data.realRobNum) == true then return end
    local tag = pSender:getTag()
    local teams = self.data.teams or {}
    local teamData = nil
    for index = 1, #teams do
        showIdx = index
        if not string.isNilOrEmpty(self.myAllianceId) then 
            showIdx = self.myAllianceId == teams[index].allianceId and 1 or 2
        end

        if showIdx == tonumber(pSender:getTag()) then
            teamData = teams[index]
            break
        end
    end
    if table.isNilOrEmpty(teamData) == true then return end

    local champion = self.data.sessionType ~= "0" and 1 or 0
    local params = {infoType=2,champion=champion,allianceInfo=teamData}
    local view = Drequire("game.dragonBattle.S11.DragonBattleS11AgainstInfoView"):create(params)
	if view then 
		PopupViewController:addPopupView(view)
	end
end

function DragonBattleS11FightCell:addSpineAni(data)
    self.ui.m_aniNode:removeAllChildren()
    local nowtime = tonumber(GlobalData:call("getWorldTime"))
    local mark = os.date("!%a;%b;%d;%Y;%W", nowtime)
    local slots = splitString(mark, ";")
    local cellMark = os.date("!%a;%b;%d;%Y;%W", self.time/1000)
    local cellslots = splitString(cellMark, ";")
    local showAni = atoi(slots[5]) == atoi(cellslots[5])
    
	local atlasfile    = "sk_dbS11_face_duizhanuitx.atlas"
    local jsonfile     = "dbS11_duizhanuitx.json"
    local lightAnim = utils.createSpineAnimation(atlasfile, jsonfile)
    if lightAnim then
		self.ui.m_aniNode:addChild(lightAnim)
        if showAni then
            lightAnim:setAnimation(0, "animation", true)
        end
        self.ui.m_aniNode:setVisible(showAni)
	end
end

return DragonBattleS11FightCell