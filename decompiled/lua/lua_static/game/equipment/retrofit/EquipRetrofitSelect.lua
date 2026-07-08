local EquipRetrofitSelect = class('EquipRetrofitSelect', cc.Layer)
local Utils = Drequire('game.formationTrain.utils.Utils')
local RetrofitBase = Drequire('game.equipment.retrofit.RetrofitBase')
local EquipRetrofitSelCell = class("EquipRetrofitSelCell", cc.Layer)

function EquipRetrofitSelect:create(idx)
    local view = EquipRetrofitSelect.new()
    CCBLoadFile('EquipRetrofitSelect', view)
    view:initView()
    return view
end

function EquipRetrofitSelect:initView()
    registerTouchHandler(self)
    registerNodeEventHandler(self)
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
    self.m_dataList = {}
    self.m_tableView = Utils.createMultiColTableView({parent = self.m_infoList, owner = self})

    -- 103735=空
    self.m_selNoneLabel:setString(getLang('103735'))
end

function EquipRetrofitSelect:refreshView(equips)
    self.m_equips = equips
    local equipList = equips.data
    self.m_dataList = self.retrofitModel:getRetrofitEquips(equipList)
    --标题
    local equipId = equipList[1]
    local equipCfg = self.configModel:getEquipDataById(equipId)
    self.m_selTitleLabel:setString(getLang("169614", getLang(equipCfg.name)))
    self.m_selNoneLabel:setVisible(#self.m_dataList<=0)

    self.m_tableView:reloadData()
end

function EquipRetrofitSelect:gridAtIndex(tab, idx)
    if idx >= #self.m_dataList then
		return nil
	end
    local dataIdx = idx+1
    local cell = tab:dequeueGrid()
	if not cell then
		cell = EquipRetrofitSelCell:create()
	end
	cell:refreshCell(self.m_dataList[dataIdx], idx);
	return cell
end

function EquipRetrofitSelect:numberOfCellsInTableView(tab)
    return math.ceil(#self.m_dataList / 5)
end

function EquipRetrofitSelect:numberOfGridsInCell(tab)
    return 5
end

function EquipRetrofitSelect:gridSizeForTable(tab, idx)
    return 108, 108
end

function EquipRetrofitSelect:onTouchBegan( x, y )
	self.touchBegan = false
	if not isTouchInside(self.m_touchNode, x, y) and self:isVisible() then
		self.touchBegan = true
	end
    return true
end

function EquipRetrofitSelect:onTouchMoved(x, y)
end

function EquipRetrofitSelect:onTouchEnded(x, y)
	if self.touchBegan and not isTouchInside(self.m_touchNode, x, y) then
		self:hide()
	end
end

function EquipRetrofitSelect:hide()
    -- body
    if self:getParent() then
        self.m_parentNode = self:getParent()
        self:retain()
        self:removeFromParent()
    end
end

function EquipRetrofitSelect:show()
    if not self:getParent() then
        self.m_parentNode:addChild(self)
        self:release()
    end
end

function EquipRetrofitSelect:onEnter()
    
end

function EquipRetrofitSelect:onExit()

end


---------------EquipRetrofitSelCell-------------
function EquipRetrofitSelCell:create()
    local cell = EquipRetrofitSelCell.new()
    CCBLoadFile('EquipRetrofitSelCell', cell)
    cell:initView()
    return cell
end

function EquipRetrofitSelCell:initView()
    registerNodeEventHandler(self)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function EquipRetrofitSelCell:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx

    self.m_moreButton:setVisible(false)
    self.m_isWear = info:call('getBeOn')
    --基础图标
    local euuid = info:call('getUuid')
    self.m_picNode:removeAllChildren()
    local dict = CCDictionary:create()
    dict:setObject(self.m_picNode, "node");
    local dict2 = CCDictionary:create()
    dict2:setObject(CCString:create(euuid), "eUuid")
    dict2:setObject(CCString:create("90"), "size")
    dict2:setObject(CCString:create("0"), "noStrengthLv");
    dict:setObject(dict2, "data")
    Drequire("game.equipment.EquipmentIcon"):create(dict)
    --hero
    local heroId = info:call('getHeroId')
    self.m_onSpr:setVisible(self.m_isWear and heroId == '')
    self.m_heroNode:setVisible(self.m_isWear and heroId ~= '')
    if self.m_heroNode:isVisible() then
        self.m_heroPicNode:removeAllChildren()
        local pic = HeroManager.getHeroHeadPicName(heroId)
        local spr = CCLoadSprite:createSprite(pic)
        spr:setScale(0.3)
        self.m_heroPicNode:addChild(spr)
    end
end

function EquipRetrofitSelCell:onTouchBegan( x, y )
	self.touchX = 0
	self.touchY = 0
	self.touchCell = false
	if isTouchInsideVis(self.m_touchNode, x, y) then
		self.touchX = x
		self.touchY = y
		self.touchCell = true
		return true
	end
end

function EquipRetrofitSelCell:onTouchMoved(x, y)
	if self.touchCell and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 100 then
        self.touchCell = nil
    end
end

function EquipRetrofitSelCell:onTouchEnded(x, y)
	if self.touchCell and self.m_touchNode:isVisible() then
		self:onTouchCell()
	end
end

function EquipRetrofitSelCell:onTouchCell()
    if self.m_isWear then
        local function fun(  )
            self:gotoEquipNewUseView()
        end
        YesNoDialog:call("show", getLang("111680"), cc.CallFunc:create(fun))
        return
    end
    gNotifierCenter:trigger(Events.EquipRetrofitSelectItem, self.m_info:call('getUuid'))
end

function EquipRetrofitSelCell:gotoEquipNewUseView(  )
    
    local minfo = self.m_info
    
    if isFunOpenByKey("PlayerEquipmentUI_New") then 
        local dict = {}
        dict.heroId = minfo:call("getHeroId")
        dict.site = minfo:call("getSite")
        dict.fromView = 1


        local view = Drequire("game.hero.NewUI_v2.NewEquipNewUseView_v2025"):create(dict)
        PopupViewController:addPopupInView(view)
    else 
       
        local dict = CCDictionary:create()
        dict:setObject(CCString:create("EquipNewUseView"), "name")
        dict:setObject(CCString:create(minfo:call("getSite")), "site")
        dict:setObject(CCString:create(1), "fromView")
        dict:setObject(CCString:create(minfo:call("getHeroId")), "heroId")
        LuaController:call("openPopViewInLua", dict)
    end 
	
end

function EquipRetrofitSelCell:onEnter()
end

function EquipRetrofitSelCell:onExit()
    
end

return EquipRetrofitSelect