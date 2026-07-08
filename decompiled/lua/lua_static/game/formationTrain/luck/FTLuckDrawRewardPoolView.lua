--@Description: 奖池预览
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-28 11:05:47

local FTLuckDrawRewardPoolView = class('FTLuckDrawRewardPoolView', function()
    return PopupBaseView:create()
end)
local FTFilterBtn = Drequire('game.formationTrain.bag.FTFilterBtn')
FTLuckDrawRewardPoolView.__index = FTLuckDrawRewardPoolView

local XMLData = CCCommonUtilsForLua:getGroupByKey("formation_train_effect")

local GroupSize = 4 --8 防止需求变更回8，使用GroupSize控制

local FTQuality = {
	5,4,3,2
}
local FTGroup = {
	1,2,3,4,5,6,7,8
}
local GroupName = {
	[1] = '9712276',
	[2] = '9712277',
	[3] = '9712278',
	[4] = '9712279',
	[5] = '164443',
	[6] = '164444',
	[7] = '164445',
	[8] = '164446'
}

function FTLuckDrawRewardPoolView:create( ... )
	local view = FTLuckDrawRewardPoolView.new()
	Drequire("game.formationTrain.luck.FTLuckDrawRewardPoolView_ui"):create(view)
	if view:initView() then
		return view
	end
end

function FTLuckDrawRewardPoolView:initView( ... )
    for i=1,GroupSize do
        self.ui["m_btnLbl"..i]:setString(getLang(GroupName[i]))
    end
    self:registerTouchFuncs()
    self:parseXMLData()
	self:initData()
	return true
end

function FTLuckDrawRewardPoolView:parseXMLData(  )
    self.m_data = {} --[i][j] group,position
    for i=1,GroupSize do --兵种
        self.m_data[i]={}
        for j=1,8 do --8个位置
            self.m_data[i][j] = {select=false,data={},parent=self,pos=j}
        end
    end
    for k,prop in pairs(XMLData) do
        if not string.isNilOrEmpty(prop.position) and not string.isNilOrEmpty(prop.group) then
            local qualityTbl = string.split(prop.quality,"|")
            local valueTbl = string.split(prop.value,"|")
            if #qualityTbl == #valueTbl then
                local t = {}
                for i=1,#qualityTbl do
                    if tonumber(valueTbl[i]) > 0 then
                        table.insert(t,{quality=tonumber(qualityTbl[i]),value=tonumber(valueTbl[i])})
                    end
                end
                local groupTbl = string.split(prop.group,",")
                local positionTbl = string.split(prop.position,",")
                
                for index,group in pairs(groupTbl) do
                    local _group = tonumber(group) 
                    if _group <= GroupSize then               
                        for _,pos in pairs(positionTbl) do
                            local _position = tonumber(pos)
                            table.insert(self.m_data[_group][_position].data,        
                            {
                                id=prop.id,
                                value=t,
                                dialog=prop.dialog,
                                valuetype=atoi(prop.valuetype)                   
                            })
                        end
                    end             
                end
            end
        end
    end
    for i=1,GroupSize do
        for j=1,8 do
            table.sort(self.m_data[i][j].data,function(a,b)
                return tonumber(a.id)<tonumber(b.id)
            end)
        end
    end
end

function FTLuckDrawRewardPoolView:initData(  )
	-- 初始化数据
    self:parseXMLData()
    self.selectIndex = 1
    self:updateTabData()
end

function FTLuckDrawRewardPoolView:updateTabData(  )
    for i=1,GroupSize do
        if self.selectIndex == i then
            --选中
            self.ui["m_btnSpr"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn2.png"))
            self.ui["m_btnLbl"..i]:setColor(cc.c3b(167, 219, 245))
        else
            self.ui["m_btnSpr"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "ft_filter_btn1.png"))
            self.ui["m_btnLbl"..i]:setColor(cc.c3b(126, 138, 144))
        end
    end
    self._tabData = self.m_data[self.selectIndex]
    self.ui:setTableViewDataSource('m_pTableView', self._tabData)
end

function FTLuckDrawRewardPoolView:onTouchBegan(x, y)
    self._clickTempNum = 0
    self.onClickSelf = false
    if isTouchInside(self.ui.m_touchNode,x,y) then
        self.onClickSelf = true
        for i=1,GroupSize do
            if isTouchInside(self.ui["m_btnSpr"..i],x,y) then
                self._clickTempNum = i
                break
            end
        end
        
    end
    return true
end

function FTLuckDrawRewardPoolView:onTouchMoved(x, y)

end

function FTLuckDrawRewardPoolView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) and not self.onClickSelf then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    elseif self._clickTempNum ~= 0 then
        for i=1,GroupSize do
            if isTouchInside(self.ui["m_btnSpr"..i],x,y) and self._clickTempNum == i then
                if self.selectIndex ~= i then
                    self.selectIndex = i
                    self:updateTabData()
                    break
                end
            end
        end
    end
end
local offset_y = 80
local base_height = 55
function FTLuckDrawRewardPoolView:cellSizeForTable(tab, idx)
    local _data = self._tabData[idx+1]
    if _data.select then
        return 570, base_height+offset_y * #_data.data
    else
        return 570,base_height
    end
end

function FTLuckDrawRewardPoolView:onClickArrow(pos)
    local old_offset = self.ui.m_pTableView:getContentOffset()
    self._tabData[pos].select = not self._tabData[pos].select
    local add = self._tabData[pos].select and -1 or 1
    self:updateTabData()
    local height = #self._tabData[pos].data * offset_y * add
    old_offset.y = old_offset.y + height
    self.ui.m_pTableView:setContentOffset(old_offset)
end

return FTLuckDrawRewardPoolView