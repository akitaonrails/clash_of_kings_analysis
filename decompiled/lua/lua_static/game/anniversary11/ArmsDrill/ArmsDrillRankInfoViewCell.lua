local ArmsDrillRankInfoViewCell = class("ArmsDrillRankInfoViewCell", function()
    return cc.Layer:create()
end)

function ArmsDrillRankInfoViewCell:create()
	local view = ArmsDrillRankInfoViewCell.new()
	Drequire("game.anniversary11.ArmsDrill.ArmsDrillRankInfoViewCell_ui"):create(view, 0)
	view:initView()
	return view
end

function ArmsDrillRankInfoViewCell:initView()
    self.ctrl = require("game.anniversary11.StageTaskNA.StageTaskNAController").getInstance()
end

function ArmsDrillRankInfoViewCell:refreshCell(_info, idx)
	self.m_index = idx
    self.m_info = _info
    local info = _info.u_info
    local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
    if uid == _info.id then
        local myRank = self.ctrl:getSelfRankInfo()
        info = myRank and myRank.u_info or info
    end
    
    for i=1,3 do
        self.ui["m_sprBG"..i]:setVisible(self.m_index == i)
        self.ui["m_numspr"..i]:setVisible(self.m_index == i)
    end
    self.ui.m_numText:setVisible(self.m_index > 3)  
    if self.m_index > 3 then
        self.ui.m_numText:setString(CC_ITOA(self.m_index))
    end
    self.ui["m_sprBG4"]:setVisible(self.m_index > 3)

    local allname = ""
    local name = info.name or ""
    if _info.sid then
        allname = "#".._info.sid
    end
    if not string.isNilOrEmpty(info.abbr) then
        allname = allname.."("..info.abbr..")"
    end
    self.ui.m_text1:setString(name)
    self.ui.m_text2:setString(allname)
    self.ui.m_text3:setString(CC_CMDITOAL(atoi(_info.score)))

    self.ui.m_headNode:removeAllChildren()
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, info.pic, info.picfraId, info.picVer, 55)
    self.ui.m_headNode:addChild(head)
end

function ArmsDrillRankInfoViewCell:onClickHead()
    if not self.m_info then return end
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("RoleInfoView"), "name")
	dict:setObject(CCString:create(self.m_info.id), "uid")
	LuaController:call("openPopViewInLua", dict)
end

return ArmsDrillRankInfoViewCell