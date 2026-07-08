-- @Author: yanwei
-- @Date:   2020-12-21 15:17:32
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-12-21 16:10:49
-- 战报MVP输出排行cell
local MailBattleReportMVPOutCell = class('MailBattleReportMVPOutCell', cc.Node)

function MailBattleReportMVPOutCell:create( params )
	local cell = MailBattleReportMVPOutCell.new()
	CCBLoadFile('NEW_BattleReport2_MVP_OutCell', cell)
	cell:initView(params)
	return cell
end

function MailBattleReportMVPOutCell:initView( params )
	self.m_data = params
	local armyInfo = params.armyInfo
	local armyId = armyInfo.armyId
	local race = params.race
	local star = armyInfo.armyStar
	local userName = armyInfo.userName
	local idx = params.idx
	
	local armName = ArmyController:call("getArmyNameById", armyId, race)
    local armIcon = ArmyController:call("getArmyIconById", armyId, race)
    local armLevel = CCCommonUtilsForLua:call("getPropByIdGroup","arms",armyId,"level")
    local armIcon1 = string.format("Roman_%s.png", armLevel)
    local star = tonumber(star) or ArmyController:call('getStarlvById', armyId)
    local iconNode = SoldierIconCell:call("create", armIcon, 70, armyId, true, star)
    self["m_armyIcon"]:addChild(iconNode)
    -- 等级
    if string.isNilOrEmpty(armIcon1) then
        self["m_armyName"]:setString(armName)
    else
        local spr = CCLoadSprite:createSprite(armIcon1)
        spr:setPositionY(-30)
        self["m_bgArmyName"]:setVisible(false)
        self["m_armyIcon"]:addChild(spr)
    end

    self.m_lblNum:setString(idx..'.')
    self.m_lblName:setString(armName)
    self.m_lblUserName:setString(userName)
end

return MailBattleReportMVPOutCell