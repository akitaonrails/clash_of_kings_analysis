-- 【英雄抽卡奖池：视图类】
-- 【Awen 2017-12-11】

local HeroManager = require("game.hero.HeroManager")

HeroLuckDrawRewardPoolView = class("HeroLuckDrawRewardPoolView", function()
    return PopupBaseView:create()
end)
HeroLuckDrawRewardPoolView.__index = HeroLuckDrawRewardPoolView

------------------------------------------ HeroLuckDrawRewardPoolView Start --------------------------------------------
function HeroLuckDrawRewardPoolView.create( _type )
	local view = HeroLuckDrawRewardPoolView.new()
	Drequire("game.hero.LuckDraw.HeroLuckDrawRewardPoolView_ui"):create(view, 0)
	if view:initView( _type ) == false then
		return nil
	end
  	return view
end

function HeroLuckDrawRewardPoolView:initView( _type )
    -- if self:init(true, 0) == false then
    --     return false    
    -- end
	Dprint("HeroLuckDrawRewardPoolView: type=".._type)
    local isLoadHero2 = CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    local touchNode = tolua.cast(self, "cc.CCIFTouchNode")
    touchNode:call("setTouchEnabled", true)
    touchNode:call("setSwallowsTouches" , true)

    -- 标题
    self.ui.m_titleTxt:setString(getLang("169941"))     -- 奖池预览

    -- 更新动态资源
    if (isLoadHero2 and (not CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero2_face"))) then
    	self.ui.m_bg:removeAllChildren()
        self.ui.m_dybg:setVisible(true)
    end

    self:setData(_type)

    return true
end

function HeroLuckDrawRewardPoolView:setData( _type )
	local xmlData = CCCommonUtilsForLua:getGroupByKey("general_draw")
    local itemHero = {}
    local itemGoods = {}
    local AllHeroList = HeroManager.getHeroInfo()
    local _now = GlobalData:call("getTimeStamp")
	for k,v in pairs(xmlData) do
        local show = v.show or 0
        local library = v.library or 0
		if tonumber(show) > 0 and tonumber(library) == tonumber(_type) then
            local value = {id = v.item_id, order = tonumber(v.order) or 0}
            local _isAdd = true
            if v.activity_type then
                value.activity_type = v.activity_type
                value.start_time = v.start_time
                value.end_time = v.end_time
                value.para1 = v.para1
                if v.activity_type==HeroLuckDrawController.TYPE_ACT_LIMIT then
                    local _startTime = tonumber(v.start_time) / 1000
                    local _endTime = tonumber(v.end_time) / 1000
                    _isAdd = (_now>=_startTime and _now<_endTime)
                end
            end
            if _isAdd then
                if v.type == HeroLuckDrawController.TYPE_HERO then
                    if AllHeroList[v.item_id] then
                        itemHero[#itemHero + 1] = value
                    end
                else
                    itemGoods[#itemGoods + 1] = value
                end
			end
		end
	end


    function sortByOrder( a,b )
        return tonumber(a.order) > tonumber(b.order)
    end

    table.sort(itemHero, sortByOrder)
    table.sort(itemGoods,sortByOrder)
	-- dump(itemHero, 'HeroLuckDrawRewardPoolView:setData itemHero')
	-- dump(itemGoods, 'HeroLuckDrawRewardPoolView:setData itemGoods')

    local changecolor = not self.ui.m_dybg:isVisible()
    local columnCount = 3
    self.sourceData = {}
    if #itemHero > 0 then
        local lineArray = {}
        lineArray.type = 1
        lineArray.title = '169951'      -- 169951=英雄奖励
        table.insert(self.sourceData, lineArray)

        for i=1,#itemHero,columnCount do
            local lineArray = {}
            lineArray.type = 0
            lineArray.changecolor = changecolor
            lineArray.data = {}
            for j=i,i+columnCount-1 do
                if j <= #itemHero then
                    table.insert(lineArray.data, itemHero[j])
                end
            end
            table.insert(self.sourceData, lineArray)
        end
    end

    -- 分隔符
    if #itemGoods > 0 then
        local lineArray = {}
        lineArray.type = 1
        lineArray.title = '169952'      -- 道具奖励
        table.insert(self.sourceData, lineArray)

        for i=1,#itemGoods,columnCount do
            local lineArray = {}
            lineArray.type = 0
            lineArray.changecolor = changecolor
            lineArray.data = {}
            for j=i,i+columnCount-1 do
                if j <= #itemGoods then
                    table.insert(lineArray.data, itemGoods[j])
                end
            end
            table.insert(self.sourceData, lineArray)
        end
    end
    dump(self.sourceData, 'HeroLuckDrawRewardPoolView:setData sourceData')

    self.ui:setTableViewDataSource('m_tableView', self.sourceData)
end

function HeroLuckDrawRewardPoolView:cellSizeForTable(tab, idx)
    Dprint('HeroLuckDrawRewardPoolView:refreshCell.')
    if self.sourceData[idx+1].type == 0 then
        return 540,170
    else
        return 540,60
    end
end

function HeroLuckDrawRewardPoolView:onEnter()
	Dprint("HeroLuckDrawRewardPoolView:onEnter")
    local function onRefresh( ref )
        self:onCloseBtnClick()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "HeroLuckDrawRewardPoolView.close")
end

function HeroLuckDrawRewardPoolView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "HeroLuckDrawRewardPoolView.close")  
end

function HeroLuckDrawRewardPoolView:onTouchBegan(x, y)
	self.touchBeganX = x
	self.touchBeganY = y
	return true
end

function HeroLuckDrawRewardPoolView:onTouchMoved(x, y)
end

function HeroLuckDrawRewardPoolView:onTouchEnded(x, y)
	if (not isTouchInside(self.ui.m_baseNode, self.touchBeganX, self.touchBeganY)) then
		self:onCloseBtnClick()
	end
end

function HeroLuckDrawRewardPoolView:onCloseBtnClick(  )
	PopupViewController:call("removePopupView", self)
end

return HeroLuckDrawRewardPoolView