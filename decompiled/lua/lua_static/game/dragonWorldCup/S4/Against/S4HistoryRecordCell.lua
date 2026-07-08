-- 世界杯S4 历史战绩Cell
local S4HistoryRecordCell = class("S4HistoryRecordCell",
	function()
		return cc.Layer:create()
	end
)

local typeStr = {
    [1] = "52133112",
    [2] = "52133139",
    [3] = "52133140",
    [4] = "52133191",
}

function S4HistoryRecordCell:create()
	local view = S4HistoryRecordCell.new()
    Drequire("game.dragonWorldCup.S4.Against.S4HistoryRecordCell_ui"):create(view)
    view:initView()
	return view
end

function S4HistoryRecordCell:initView()
    self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
	self:setSwallowsTouches(false)
end

function S4HistoryRecordCell:refreshCell(info, idx)
	self.info = info
    self.idx = idx
    self.index = info.index
    self.time = tonumber(info.time) or 0
    self.allianceId = info.team[1].allianceId
    self.dwcs4Ctrl:setAllianceFlag(info.team[1].icon, self.ui.m_leftFlagNode, 100)
    self.dwcs4Ctrl:setAllianceFlag(info.team[2].icon, self.ui.m_rightFlagNode, 100)
    self.ui.m_lblType:setString(getLang(typeStr[atoi(info.type)] or ""))
    self:setCountry(self.ui.m_country1, info.team[1].country)
    self:setCountry(self.ui.m_country2, info.team[2].country)
    self.ui.m_lblScore:setString(string.format("%s : %s", info.team[1].score or "", info.team[2].score or ""))
    local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", self.time/1000), CCCommonUtilsForLua:call("timeStampToHour", self.time/1000) )
    self.ui.m_lblTime:setString(timeStr)
    local str1 = string.format("%s#%s", info.team[1].abbr or "", info.team[1].serverId or "")
    local str2 = string.format("%s#%s", info.team[2].abbr or "", info.team[2].serverId or "")
    self.ui.m_leftWinLbl:setString(str1)
    self.ui.m_leftLoseLbl:setString(str1)
    self.ui.m_rightWinLbl:setString(str2)
    self.ui.m_rightLoseLbl:setString(str2)
    self.ui.m_spr1:setVisible(atoi(info.type) <= 1)
    self.ui.m_spr2:setVisible(atoi(info.type) > 1)
    local isLeftWin = info.team[1].isWin
    self.ui.m_leftWinNode:setVisible(isLeftWin)
    self.ui.m_rightWinNode:setVisible(not isLeftWin)
    self.ui.m_leftLoseNode:setVisible(not isLeftWin)
    self.ui.m_rightLoseNode:setVisible(isLeftWin) 
    self.ui.m_spr9Bg1:setVisible(isLeftWin)
    self.ui.m_spr9Bg2:setVisible(not isLeftWin)

    self.ui.m_sprL:setScale(0.3)
    self.ui.m_sprR:setScale(0.3)
    self.ui.m_sprL:setVisible(false)
    self.ui.m_sprR:setVisible(false)
    local cf = CCLoadSprite:call("getSF","world_cup_crystal_build_icon.png")
	if nil ~= cf then
		self.ui.m_sprL:initWithSpriteFrame(cf)
        self.ui.m_sprR:initWithSpriteFrame(cf)
	end
    self.ui.m_sprL:setVisible(info.team[1].crystalMine)
    self.ui.m_sprR:setVisible(info.team[2].crystalMine)
end

function S4HistoryRecordCell:setCountry(spr, country)
    spr:setVisible(false) -- 屏蔽国旗
	if country == nil or country == "" then
		country = "UN"
	end
	country = country .. ".png"
	local cf = CCLoadSprite:call("getSF",country)
	if nil ~= cf then
		spr:initWithSpriteFrame(cf)
	end
end

function S4HistoryRecordCell:onEnter( ... )

end

function S4HistoryRecordCell:onExit( ... )

end

function S4HistoryRecordCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if isTouchInsideVis(self.ui.m_spr9Bg, x, y) then
        return true
    end
    return false
end

function S4HistoryRecordCell:onTouchMoved(x, y)
    if self.touchMoved == false then
        if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) > 50 then
            self.touchMoved = true
        end
    end
end

function S4HistoryRecordCell:onTouchEnded(x, y)
    if self.touchMoved then
        return
    end
end

return S4HistoryRecordCell