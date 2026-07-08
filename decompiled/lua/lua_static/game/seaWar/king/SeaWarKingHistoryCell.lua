-- 新海域历届海域之王cell
local SeaWarKingHistoryCell = class("SeaWarKingHistoryCell", function() return cc.Layer:create() end)

function SeaWarKingHistoryCell:create()
    local view = SeaWarKingHistoryCell.new()
    Drequire("game.seaWar.king.SeaWarKingHistoryCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarKingHistoryCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarKingHistoryCell:refreshCell( data, idx )
    self.uid = data.uid
    self.ui.m_lbl1:setString(data.name)
    self.ui.m_lbl2:setString("#" .. data.sid)
    local ymd = CCCommonUtilsForLua:call("timeStampToUTCDate", atoi(data.time)/1000)
    self.ui.m_lbl3:setString(ymd)
    local info_pic      = data.pic or ""
	local info_picVer   = data.picVer or ""
	local info_uid      = data.uid or ""
    local info_picfraId = data.picfraId or ""
    local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 80)
    self.ui.m_icon:removeAllChildren()
    self.ui.m_icon:addChild(headIcon)
end

function SeaWarKingHistoryCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if touchInside(self.ui.m_bg, x, y) then
        return true
    end
    return false
end

function SeaWarKingHistoryCell:onClickConfirm(pSender, event)
    if not self.swCtrl:isEliteCanOp() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000202"))
		return
	end
    local params = {
        toUid = self.uid,
        auth = self.swCtrl:getCampAuth().SA_CAMP_APPLY_PASS_MAN,
        type = 1
    }
	self.swCtrl:reqSetCamp(params)
end

function SeaWarKingHistoryCell:onClickRefuse(pSender, event)
    if not self.swCtrl:isEliteCanOp() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("80000202"))
		return
	end
	local params = {
        toUid = self.uid,
        auth = self.swCtrl:getCampAuth().SA_CAMP_APPLY_NO,
        type = 1
    }
	self.swCtrl:reqSetCamp(params)
end

return SeaWarKingHistoryCell