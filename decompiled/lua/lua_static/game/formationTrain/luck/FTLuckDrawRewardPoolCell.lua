--@Description: 阵法奖池预览cell
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-28 14:56:17

local FTLuckDrawRewardPoolCell = class('FTLuckDrawRewardPoolCell', function ( ) 
	return CCTableViewCell:new() 
end)

local splitColor = "<c deb887ff>"
local qualityColor = {
    [1] = "<c ffffffff>",
    [2] = "<c 84E9AAFF>",
    [3] = "<c 3DA4C6FF>",
    [4] = "<c 9C64AEFF>",
    [5] = "<c D07C44FF>"
}
--@region 
local NumLbl = {
	[1] = '137054',--I
	[2] = '137055',--II
	[3] = '137056',
	[4] = '137057',
	[5] = '137058',
	[6] = '137059',
	[7] = '137060',
	[8] = '137061',
}

function FTLuckDrawRewardPoolCell:create( ... )
	-- body
    local view = FTLuckDrawRewardPoolCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"FTLuckDrawRewardPoolCell.ccbi",0,nil,true,{"onClickArrow"})
    view:initView()
	return view
end

function FTLuckDrawRewardPoolCell:initView( ... )
    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
end

function FTLuckDrawRewardPoolCell:refreshCell(info , idx)
    self.data = info.data
    self.parent = info.parent
    self.select = info.select
    self.pos = info.pos
    self.ui.m_lblName:setString(getLang("9711890",getLang(NumLbl[info.pos])))
    self:setState()
end

function FTLuckDrawRewardPoolCell:setState( )
    self.ui.m_arrowSpr:setRotation(self.select and 90 or 0)
    if self.select then
        self.ui.m_contentNode:setVisible(true)
        self:createProps()
    else
        self.ui.m_titleNode:setPositionY(0)
        self.ui.m_contentNode:setPositionY(0)
        self.ui.m_contentNode:setVisible(false)
    end
end
--@endregion
local offset_y = 80
function FTLuckDrawRewardPoolCell:createProps( )       
    self.ui.m_contentNode:removeAllChildren()
    local function createProps(info)
        local node = cc.Node:create()
        local name = cc.Marquee:create()
        name:setAnchorPoint(cc.p(0, 0.5))
        name:setFontSize(22)
        name:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        name:setContentSize(cc.size(530, 30))
        name:setColor(cc.c3b(236, 220, 170))
        name:setString(getLang(info.dialog))
        name:setPositionY(-20)
        node:addChild(name)
        local text = getLang("9712270") --9712270=<s 22>最大值：
        for k,prop in ipairs(info.value) do
            local color = qualityColor[prop.quality]
            local strValue = self.control:getValueByValueType(prop.value, info.valuetype)
            text = table.concat({text,color,strValue})
            if k ~= #info.value then
                text = text..splitColor.." | "
            end
        end
        local _richDesc = IFHyperlinkText:call("create",text,cc.size(500,0), false, false)
        _richDesc:setAnchorPoint(ccp(0,0.5))        
        _richDesc:setPositionY(-55)
        node:addChild(_richDesc)
        return node
    end
    local height = 0
    for k,v in ipairs(self.data) do
        local node = createProps(v)
        node:setPosition(ccp(20,height))
        self.ui.m_contentNode:addChild(node)
        height = height - offset_y
    end
    self.ui.m_titleNode:setPositionY(0-height)
    self.ui.m_contentNode:setPositionY(0-height)
end

function FTLuckDrawRewardPoolCell:onClickArrow( )
    self.parent:onClickArrow(self.pos)
end

return FTLuckDrawRewardPoolCell