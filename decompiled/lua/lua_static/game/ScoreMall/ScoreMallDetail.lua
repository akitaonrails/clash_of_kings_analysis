-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分详情
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local ScoreMallDetail = class('ScoreMallDetail', PopupBaseView)

function ScoreMallDetail:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallDetail.ccbi",0,nil,true,
    {"onClickOk"})
	self:initView()
end

function ScoreMallDetail:initView()
	self.m_contentNodes = {self.ui.m_contentBase1,self.ui.m_contentBase2}
    self:registerTouchFuncs()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang('190015'))--190015=确定
    -- 380018=订单明细
    -- 380019=积分明细
    self.m_switchNames = { getLang('380018'), getLang('380019')}
    local staticTextArr = {
        {self.ui.m_lblTitle,getLang( '380019' ) },
		{self.ui.m_headTxt1,getLang( '380020' ) },
		{self.ui.m_headTxt2,getLang( '380021' ) },  -- 380021=名称
		{self.ui.m_headTxt3,getLang( '380022' ) },  -- 380022=数量
        {self.ui.m_headTxt4,getLang( '380020' ) },
		{self.ui.m_headTxt5,getLang( '380017' ) },  -- 380017=积分
		{self.ui.m_headTxt6,getLang( '105504' ) },  -- 105504=内容
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end

    self:initTableView()
    self:getMgrIns():getEvent('refreshDetailView'):add(self.updateView,self)
    self:setSwitch()
    self:getMgrIns():reqDetailData()
	return true
end

function ScoreMallDetail:updateView(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    local buyInfo = tbl.buyInfo
    if not table.isNilOrEmpty(buyInfo) then
        table.sort(buyInfo, function(a, b)
            return atoi(a.time) > atoi(b.time)
        end)
        self:setTableViewDataSource("m_content1", buyInfo)
    end
    local integralInfo = tbl.integralInfo
    if not table.isNilOrEmpty(integralInfo) then
        table.sort(integralInfo, function(a, b)
            return atoi(a.time) > atoi(b.time)
        end)
        self:setTableViewDataSource("m_content2", integralInfo)
    end
end

function ScoreMallDetail:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = self.ui.m_bg:getContentSize().width - 10
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,60,bw},parKey="ScoreMallDetail"},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        self:resetSwtichLabelColor(1)
	end
end

function ScoreMallDetail:toggleIdx( switchIdx )
	self.m_curIdx = switchIdx
    self:resetSwtichLabelColor(switchIdx)
	for i,v in ipairs(self.m_contentNodes) do
		v:setVisible( i == switchIdx )
	end
end

function ScoreMallDetail:resetSwtichLabelColor(switchIdx)
	if self.m_touchGroup then
		local btns = self.m_touchGroup.m_btns
		for k,v in ipairs(btns) do
			local color = k == switchIdx and cc.c3b(255,255,255) or cc.c3b(184,172,132)
			v.m_btnTxt:setColor(color)
		end
	end
end

function ScoreMallDetail:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallDetail:onClickOk()
    self:closeSelf()
end

function ScoreMallDetail:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function ScoreMallDetail:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function ScoreMallDetail:onTouchMoved(x, y)
end

function ScoreMallDetail:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        self:closeSelf()
    end
end

function ScoreMallDetail:onCleanup()
    self:getMgrIns():getEvent('refreshDetailView'):remove(self.updateView,self)
end

function ScoreMallDetail:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_content1", 
		"game.ScoreMall.ScoreMallDetailBuyCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "ScoreMallDetailBuyCell")

    TableViewSmoker:createView(self.ui, 
        "m_content2", 
        "game.ScoreMall.ScoreMallDetailGetCell", 
        cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "ScoreMallDetailGetCell")
end

function ScoreMallDetail:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

return ScoreMallDetail