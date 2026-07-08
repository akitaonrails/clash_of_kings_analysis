-- @Author:fenghaibin 
-- @Date: 2020-04-15
-- @Description: 命运之子主页面
local DestinyChildRecordCell = class("DestinyChildRecordCell",
    function()
        return cc.Layer:create()
    end
)

DestinyChildRecordCell.__index = DestinyChildRecordCell
function DestinyChildRecordCell:create(idx, viewSize)
	self.viewSize = viewSize
    local ret = DestinyChildRecordCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"DestinyChildRecordCell.ccbi",0,viewSize,true,nil)
    ret.ctl = require("game.WelfareIntegrate.DestinyChild.DestinyChildMgr").getInstance()
    return ret
end

function DestinyChildRecordCell:refreshCell(itemData, idx)
	-- utils.dump(itemData,"refreshCell~~~")
	self.ui.m_tagLabel:setString(itemData.dialog)
	local h = self.viewSize.height - 200
	local y = self.ui.m_rootNode:getPositionY() + h
	self.ui.m_rootNode:setPositionY(y)

	self.ui.m_roundsNode:removeAllChildren()

	local pos_y = -75
	if table.isNilOrEmpty(itemData.roundArray) then
		self:createLineTxt( 20, cc.c3b(230, 68, 30), getLang("9800254"), pos_y)
		return
	end
	self.isDrawSome = false
	for k,v in ipairs(itemData.roundArray) do
		if v.isbuy == "1" then
			if k ~= 1 and self.isDrawSome then
				self.isDrawSome = false
				pos_y = pos_y - 25
				self:createLine(pos_y)
				pos_y = pos_y - 35
			end
			self:createLineTxt( 20, cc.c3b(153,238,136), getLang("9800253", v.round, v.onlyCode), pos_y)
			pos_y = pos_y - 45
			if v.winRwd == "1" then
				self:createLineTxt( 20, cc.c3b(230, 68, 30), getLang("9800255"), pos_y)
			elseif v.winRwd == "-1" then
				self:createLineTxt( 20, cc.c3b(230, 68, 30), getLang("9800256"), pos_y)
			else
				self:createLineTxt( 20, cc.c3b(230, 68, 30), getLang("9800254"), pos_y)
			end
		end
		if not string.isNilOrEmpty( v.keyStr ) then
			if not (k == 1 and v.isbuy == "0") and self.isDrawSome then
				self.isDrawSome = false
				pos_y = pos_y - 25
				self:createLine(pos_y)
				pos_y = pos_y - 25
			end
			self:createLineTxt( 20, cc.c3b(200,200,200), getLang("9800257", v.round),pos_y)
			pos_y = pos_y - 45
			self:createLineTxt( 20, cc.c3b(200,200,200), v.keyStr ,pos_y)
		end
	end

	if not self.isDrawSome then
		self:createLineTxt( 20, cc.c3b(230, 68, 30), getLang("9800254"), pos_y)
	end
end

function DestinyChildRecordCell:createLine(pos_y)
	local lineSpr =  CCLoadSprite:call("createScale9Sprite","DEC_fengexian02.png")
    lineSpr:setContentSize(cc.size(514,4))
	lineSpr:setPosition(ccp(276,pos_y))
	lineSpr:setOpacity(80)
	self.ui.m_roundsNode:addChild(lineSpr)
	self.isDrawSome = true
end

function DestinyChildRecordCell:createLineTxt( fontSize, c3bColor, dialog, pos_y )
	local t_name = cc.LabelTTF:create("", "Helvetica", fontSize)
	t_name:setColor(c3bColor)
	t_name:setPosition(cc.p(31, pos_y))
	t_name:setAnchorPoint(cc.p(0,0.5))
	t_name:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	t_name:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
	t_name:setDimensions(cc.size(520,0))
	t_name:setString(dialog)
	t_name:setContentSize( cc.size(520,0) )
	self.ui.m_roundsNode:addChild(t_name)
	self.isDrawSome = true
end

return DestinyChildRecordCell