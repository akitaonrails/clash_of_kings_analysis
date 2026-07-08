-- @Author: yanwei
-- @Date: 2021-04-01 16:22:41
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-04-01 16:22:41
-- 信物筛选
local HeroBadgeFilterView = class('HeroBadgeFilterView', PopupBaseView)

local FilterConfig = {
    color = {
        key = 'color',
        values = {0,1,2,3,4,5},
        dialog = {'41576295', '41576294', '41576293', '41576292', '41576291', '103072'}
    },
    star = {
        key = 'star',
        values = {1,2,3,4,5,6},
        dialog = {'682301', '682302', '682303', '682304', '682305', '682306'}
    },
    special = {
        key = 'special',
        values = {1,0},
        dialog = {'682370', '682329'}
    }
}

function HeroBadgeFilterView:create(selects, callback)
    local view = HeroBadgeFilterView.new()
    Drequire("game.hero.badge.HeroBadgeFilterView_ui"):create(view, 1)
    if view:initView(selects, callback) then
        return view
    end
end

function HeroBadgeFilterView:initView(selects, callback)
    registerTouchHandler(self)
    -- init
    self.m_selects = utils.deepCopy(selects) --选中项
    self.m_callback = callback

    for k,v in pairs(FilterConfig) do
        local big = string.headCharToUp(v.key)
        local node = self.ui['m_n'..big]
        if node then
            for i, dlg in ipairs(v.dialog) do
                self.ui['m_lbl'..(v.key)..i]:setString(getLang(dlg))
            end
            self:refreshTab(v.key)
        end
    end
    return true
end

function HeroBadgeFilterView:refreshTab(key)
    -- 刷新tab
    local viewConfig = FilterConfig[key]
	local values = viewConfig.values
	local big = string.headCharToUp(key)
	local small = key
	local select = self.m_selects[key] or {}
	for i, v in ipairs(values) do
        local isSelect = select[v]
		self.ui['m_btn'..big..i]:setEnabled(true)
		self.ui['m_'..small..'Nor'..i]:setVisible(not isSelect)
		self.ui['m_'..small..'Sel'..i]:setVisible(isSelect)
    end
end

function HeroBadgeFilterView:onClickKey(key, idx)
    -- 真实值
    local values = FilterConfig[key].values
    local value = values[idx]
    
    self.m_selects[key] = self.m_selects[key] or {}
    self.m_selects[key][value] = not self.m_selects[key][value]
    if not self.m_selects[key][value] then
        self.m_selects[key][value] = nil
    end

    self:refreshTab(key)
end

function HeroBadgeFilterView:onClickClose()
    self:call('closeSelf')
end

function HeroBadgeFilterView:onClickQuality(pSender)
    --品质
    local tag = pSender:getTag()
    self:onClickKey('color', tag)
end

function HeroBadgeFilterView:onClickStar(pSender)
    -- 星级
    local tag = pSender:getTag()
    self:onClickKey('star', tag)
end

function HeroBadgeFilterView:onClickSpecial(pSender)
    -- 是否为专属
    local tag = pSender:getTag()
    self:onClickKey('special', tag)
end

function HeroBadgeFilterView:onClickOK()
	if self.m_callback then
		self.m_callback(self.m_selects)
	end
	self:onClickClose()
end

function HeroBadgeFilterView:onClickClear()
    -- 清空
    for i,v in pairs(FilterConfig) do
		self.m_selects[v.key] = {}
		self:refreshTab(v.key)
	end
end

function HeroBadgeFilterView:onClickClose()
	-- body
	PopupViewController:call("removePopupView", self)
end

function HeroBadgeFilterView:onTouchBegan(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        return true
    end

    return false
end

function HeroBadgeFilterView:onTouchMoved(x, y)

end

function HeroBadgeFilterView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_sprBg, x, y) then
        self:call("closeSelf")
    end
end

return HeroBadgeFilterView