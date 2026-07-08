MagicLuckDrawRewardPoolView = class("MagicLuckDrawRewardPoolView", function()
    return PopupBaseView:create()
end)
MagicLuckDrawRewardPoolView.__index = MagicLuckDrawRewardPoolView

------------------------------------------ MagicLuckDrawRewardPoolView Start --------------------------------------------
function MagicLuckDrawRewardPoolView.create( _type,groupIndex )
    local view = MagicLuckDrawRewardPoolView.new()
    Drequire("game.magic.LuckDraw.MagicLuckDrawRewardPoolView_ui"):create(view, 0)
    if view:initView( _type,groupIndex ) == false then
        return nil
    end
    return view
end

function MagicLuckDrawRewardPoolView:initView( _type,groupIndex )
    Dprint("MagicLuckDrawRewardPoolView: type=".._type)
    Dprint("MagicLuckDrawRewardPoolView: groupIndex="..groupIndex)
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

    self:setData(_type,groupIndex)

    return true
end

function MagicLuckDrawRewardPoolView:setData( _type,groupIndex )
    local xmlData = CCCommonUtilsForLua:getGroupByKey("magic_skill")
    local itemHero = {}
    local itemGoods = {}
    local AllHeroList = MagicManager.getMagicInfo()
    local maxRate = {} 
    for k,v in pairs(xmlData) do
        local card = v.card or 0
        local groupNum = v.group_type or 0
        if tonumber(card) == tonumber(_type) and tonumber(groupNum) == groupIndex then
           
            if not maxRate[card..groupNum] then 
                maxRate[card..groupNum] = 0
            end 
            maxRate[card..groupNum] =  maxRate[card..groupNum] + tonumber(v.rate)
        end
    end
    for k,v in pairs(xmlData) do
        local card = v.card or 0
        local groupNum = v.group_type or 0
        if tonumber(card) == tonumber(_type) and tonumber(groupNum) == groupIndex then
            local value = {id = v.item_id, num = v.num, order = tonumber(v.order) or 0,rate = tonumber(v.rate) or 0} -- 物品id 物品num 物品排序order
            if v.type == MagicLuckDrawController.TYPE_HERO then
                if AllHeroList[v.item_id] then
                    value.maxRate = maxRate[card..groupNum]
                    itemHero[#itemHero + 1] = value
                end
            else
                value.maxRate = maxRate[card..groupNum]
                itemGoods[#itemGoods + 1] = value
            end
        end
    end


    function sortByOrder( a,b )
        return tonumber(a.order) > tonumber(b.order)
    end

    table.sort(itemHero, sortByOrder)
    table.sort(itemGoods,sortByOrder)

    local changecolor = not self.ui.m_dybg:isVisible()
    local columnCount = 3
    self.sourceData = {}
    if #itemHero > 0 then
        local lineArray = {}
        lineArray.type = 1
        lineArray.title = '176419'      -- 169951=英雄奖励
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
    dump(self.sourceData, 'MagicLuckDrawRewardPoolView:setData sourceData')

    self.ui:setTableViewDataSource('m_tableView', self.sourceData)
end

function MagicLuckDrawRewardPoolView:cellSizeForTable(tab, idx)
    Dprint('MagicLuckDrawRewardPoolView:refreshCell.')
    if self.sourceData[idx+1].type == 0 then
        return 540,200
    else
        return 540,60
    end
end

function MagicLuckDrawRewardPoolView:onEnter()
    Dprint("MagicLuckDrawRewardPoolView:onEnter")
    local function onRefresh( ref )
        self:onCloseBtnClick()
    end
    local t = tolua.cast(self, "cc.Node")
    local handler = t:registerHandler(onRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MagicLuckDrawRewardPoolView.close")
end

function MagicLuckDrawRewardPoolView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MagicLuckDrawRewardPoolView.close")  
end

function MagicLuckDrawRewardPoolView:onTouchBegan(x, y)
    self.touchBeganX = x
    self.touchBeganY = y
    return true
end

function MagicLuckDrawRewardPoolView:onTouchMoved(x, y)
end

function MagicLuckDrawRewardPoolView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_baseNode, self.touchBeganX, self.touchBeganY)) then
        self:onCloseBtnClick()
    end
end

function MagicLuckDrawRewardPoolView:onCloseBtnClick(  )
    PopupViewController:call("removePopupView", self)
end

return MagicLuckDrawRewardPoolView