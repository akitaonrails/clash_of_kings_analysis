local DragonBattleRecordCell1 = class("DragonBattleRecordCell1",
    function()
        return cc.Layer:create()
    end
)

function DragonBattleRecordCell1:create(param)
    local view = DragonBattleRecordCell1.new()
    Drequire("game.dragonBattle.DragonBattleReportCell1_ui"):create(view, 1)
    if view:initNode(param) then
        return view
    end
end

function DragonBattleRecordCell1:initNode(param)
    self:setData(param)
    return true
end

function DragonBattleRecordCell1:setData(param)
    self.param = param

    local strTime = format_time(param.createSecond)
    self.ui.m_timeLabel:setString(strTime)
    
    self.id = tonumber(param.id)
    self.mailId = param.mailId

    local atkColor = (param.camp == "0") and cc.c3b(222, 52, 35) or cc.c3b(69, 194, 225)
    local defColor = (param.camp == "0") and cc.c3b(69, 194, 225) or cc.c3b(222, 52, 35)

    self.ui.m_attacker:setString(param.atkAbbr)
    self.ui.m_defenser:setString(param.defAbbr)

    self.ui.m_attacker:setColor(atkColor)
    self.ui.m_defenser:setColor(defColor)

    local pointType = tonumber(param.pointType)
    local buildPic = "dragon_b" .. pointType .. ".png"

    local serverType = GlobalData:call("shared"):getProperty("serverType")
	if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        buildPic = DBTerritorialWarController:getInstance():getBuildingPic(param)
    else
        self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
        self.buildConfig = self.dwcs4Ctrl:getBuildConfig()

        if pointType == 1 then
            buildPic = "city.png"
        elseif pointType == 2 then
            buildPic = "0022.png"
        else
            if GlobalData:call("shared"):getProperty("serverType") == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                local buildData = self.buildConfig[atoi(param.pointType)]
                buildPic = buildData and buildData.pic or "city.png"
            end
        end    
    end
    
    local sf = CCLoadSprite:loadResource(buildPic)
    self.ui.m_buildSp:setSpriteFrame(sf)
    CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_buildSp, 64, true)

    self.ui.m_result:setString(getLang(tostring(5200281 + tonumber(param.result))))

    local isWin = (param.win == "1")
    if (isWin) then
        self.ui.m_result:setColor(cc.c3b(60,179,113))
    else
        self.ui.m_result:setColor(cc.c3b(162,34,0))
    end

    if pointType == WorldCityType.Little_Crystal then
        self.ui.m_buildSp:setScale(0.4)
        self.ui.m_buildSp:setPositionY(75)
    end
end

function DragonBattleRecordCell1:onEnter( ... )
    -- body
end

function DragonBattleRecordCell1:onExit()
    -- body
end


return DragonBattleRecordCell1