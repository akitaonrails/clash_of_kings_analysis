-- 新海域 海岛精英申请cell
local SeaWarIslandEliteApplyCell = class("SeaWarIslandEliteApplyCell", function() return cc.Layer:create() end)

function SeaWarIslandEliteApplyCell:create()
    local view = SeaWarIslandEliteApplyCell.new()
    Drequire("game.seaWar.elite.SeaWarIslandEliteApplyCell_ui"):create(view)
    view:initCell()
    return view
end

function SeaWarIslandEliteApplyCell:initCell()
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
    self.swCtrl = require("game.seaWar.SW_Controller").getInstance()
end

function SeaWarIslandEliteApplyCell:refreshCell( data, idx )
    self.uid = data.uid
    self.ui.m_lbl1:setString(string.format("(#%s)%s", data.crossFightSrcServerId, data.name))
    self.ui.m_lbl2:setString(getLang("155054", CC_ITOA_K(tonumber(data.power))))
end

function SeaWarIslandEliteApplyCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    self.touchMoved = false
    if touchInside(self.ui.m_bg, x, y) then
        return true
    end
    return false
end

function SeaWarIslandEliteApplyCell:onClickConfirm(pSender, event)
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

function SeaWarIslandEliteApplyCell:onClickRefuse(pSender, event)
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

return SeaWarIslandEliteApplyCell