-- @Author: yanwei
-- @Date:   2019-11-26 14:22:57
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-01-10 14:09:30
local DarkCivilizationCtr = require('game.darkCivilization.DarkCivilizationCtr')
local DarkCivDetailView = class('DarkCivDetailView', function ( ... )
	return PopupBaseView:create()
end)

function DarkCivDetailView:create(index)
    local view = DarkCivDetailView.new(index)
    Drequire("game.darkCivilization.DarkCivDetailView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function DarkCivDetailView:initView( index )
    self:registerTouchFuncs()
	self.index = index or 1--点击的是哪一个
    self.control = DarkCivilizationCtr.getInstance()
    self.buildingId = self.control.cityMap.buildingId
    self.detailInfo = nil --请求的详情信息

	self:updateInfo()
    return true
end

function DarkCivDetailView:initReward( ... )
    --走配置
    local status_dialog = CCCommonUtilsForLua:getPropByIdGroup('dark_civilization',self.buildingId, 'status_dialog')
    local status_value = CCCommonUtilsForLua:getPropByIdGroup('dark_civilization',self.buildingId, 'status_value')
    status_dialog = string.split(status_dialog, '|')
    status_value = string.split(status_value, '|')
	local data = {}
    for i = 1, #status_dialog do
        data[i] = {}
        data[i].dialog = status_dialog[i]
        data[i].value = status_value[i]
    end
	self.ui:setTableViewDataSource('m_tableReward', data)
end

function DarkCivDetailView:initHero( ... )
    if not self.detailInfo then
        return
    end
	if self.scrollView~=nil then
		return
	end
	self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    local listWeight = self.ui.m_aListNode:getContentSize().width

    local totalNum = 0
    local armyData = self.detailInfo.army or {}
    if armyData then
        local height = 0
        for i, v in ipairs(armyData) do
            local cell = Drequire("game.CivFortress.Barrack.CampDetailArmyCell"):create()
            self.scrollView:addChild(cell)

            height = cell:getContentSize().height
            local x = 0
            if i % 2 == 0 then
                x = cell:getContentSize().width
            end
            local y =  math.floor((#armyData - i) / 2) -- + #armyData % 2
            y = y * height

            cell:setPosition(cc.p(x,y))
            local data = v.id..';'..v.num..';'..v.honor
            cell:setData(data)
            cell:showMarkIcon()
            totalNum = totalNum + tonumber(v.num)
        end
        self.totalH = self.totalH + (math.floor(#armyData / 2) + #armyData % 2) * height
    end
    self.ui.m_allLabel:setString(getLang('9711734')..totalNum);

    -- title
    local titleBar = Drequire("game.CivFortress.Barrack.CampDetailTitleCell"):create()
    titleBar:setTitle(getLang("9711735"))
    self.scrollView:addChild(titleBar)
    titleBar:setPosition(cc.p(0,self.totalH))
    self.totalH = self.totalH + titleBar:getContentSize().height

    -- hero
    local heroData = self.detailInfo.hero
    if heroData then
        local hero = Drequire("game.CivFortress.Barrack.CampDetailHeroCell"):create()
        self.scrollView:addChild(hero)
        hero:setPosition(cc.p((listWeight - hero:getContentSize().width) / 2,self.totalH))
        self.totalH = self.totalH + hero:getContentSize().height
        hero:setData(heroData.id, heroData.level)
    end

    --Dprint("@@",self.totalH, self.ui.m_aListNode:getContentSize().height)

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
end

function DarkCivDetailView:initTroop( ... )
	self:initReward()
	self:initHero()
end

function DarkCivDetailView:initExplain( ... )
	if self.nodeExplain == null then
		local DarkCivExplain = Drequire('game.darkCivilization.DarkCivExplain')
		self.nodeExplain = DarkCivExplain:create()
		self.ui.m_nodeExpla:addChild(self.nodeExplain)
	else
		self.nodeExplain:updateUI()
	end
end

function DarkCivDetailView:updateInfo( ... )
	if self.index == 1 then
		self.ui.m_btnTroop:setEnabled(false)
		self.ui.m_btnExpla:setEnabled(true)
		self.ui.m_nodeTroop:setVisible(true)
		self.ui.m_nodeExpla:setVisible(false)
		self:initTroop()
	else
		self.ui.m_btnTroop:setEnabled(true)
		self.ui.m_btnExpla:setEnabled(false)
		self.ui.m_nodeTroop:setVisible(false)
		self.ui.m_nodeExpla:setVisible(true)
		self:initExplain()
	end
end

function DarkCivDetailView:onClickTroop( ... )
	--守城队伍
	self.index = 1
	self:updateInfo()
end

function DarkCivDetailView:onClickExpla( ... )
	--说明
	self.index = 2
	self:updateInfo()
end

function DarkCivDetailView:refreshDetail(  )
    self.detailInfo = self.control.detailData
    self:initTroop()
end

function DarkCivDetailView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function DarkCivDetailView:onTouchMoved(x, y)

end

function DarkCivDetailView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        PopupViewController:call("getInstance"):call("goBackPopupView")
    end
end

function DarkCivDetailView:onEnter( ... )
	registerScriptObserver(self, self.refreshDetail, MSG_DARKCIV_GET_DETAIL)
    self.control:reqDetail(self.control.cityIndex)
end

function DarkCivDetailView:onExit( ... )
	unregisterScriptObserver(self, MSG_DARKCIV_GET_DETAIL)
end

return DarkCivDetailView