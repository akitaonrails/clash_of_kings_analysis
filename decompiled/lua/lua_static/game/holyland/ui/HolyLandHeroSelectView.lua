

local HolyLandHeroSelectView = class("HolyLandHeroSelectView", PopupBaseView)
local ccud = cc.UserDefault:getInstance()

local HolyLandHeroSelectCell = class("HolyLandHeroSelectCell",cc.Layer)

local DragonColor={
    [1]="BG_yingxiongpinzhibeiban_bai.png",
    [2]="BG_yingxiongpinzhibeiban_cheng.png",
    [3]="BG_yingxiongpinzhibeiban_lv.png",
    [4]="BG_yingxiongpinzhibeiban_lan.png",
    [5]="BG_yingxiongpinzhibeiban_zi.png",
    [6]="BG_yingxiongpinzhibeiban_jin.png",
}

local HERO_TAB = {
    HERO_TAB_ALL = 0,     --全部
    HERO_TAB_COMBAT = 1,    --战斗
    HERO_TAB_DEV = 2,        -- 发展
    HERO_TAB_SUPPORT = 3,    -- 辅助
}

function HolyLandHeroSelectView:create(parmas)

	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_map_face")
	-- CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_face")


    local view = HolyLandHeroSelectView.new()
    Drequire("game.holyland.ui.HolyLandHeroSelectView_ui"):create(view, 0)
	if view:initView(parmas) == false then
		return nil
	end
  	return view
 --   if view:initView() then return view end
end


function HolyLandHeroSelectView:ctor()
  
 
end


--miniMap
function HolyLandHeroSelectView:initView(parmas)
    
    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
    self:registerScriptHandler(onNodeEvent)
    
    self.ui.m_titleLabel:setString(getLang("169041"))
	
    self:initLine()

    self.selectId = parmas.selectId or -1

    self.m_btnArr = {}
    self.m_btnArr[1] = self.ui.m_tabLabelAll
    self.m_btnArr[2] = self.ui.m_tabLabelCombat
    self.m_btnArr[3] = self.ui.m_tabLabelDev
    self.m_btnArr[4] = self.ui.m_tabLabelSupport

    self.m_teamHeroId = parmas.teamHeroId
  

    self:initTableView()
    self:refreshTabAndList(0)

    return true
end
function HolyLandHeroSelectView:initLine()
    local frameTabBlank =CCLoadSprite:call("getSF", "newHero2_line_0.png")
    if frameTabBlank then 
        for index = 1,3 do 
          local line =    cc.Sprite:createWithSpriteFrame(frameTabBlank)
          if line then 
            self.ui["m_tabLine".. (index - 1)]:addChild(line)
          end 
        end 
    end 
end 
--刷新UI的方法
function HolyLandHeroSelectView:onEnter()
end 



function HolyLandHeroSelectView:onClickBtnTab(pSender, event)

    local tag = pSender:getTag()

    self:refreshTabAndList(tag)
end 


function HolyLandHeroSelectView:refreshTabAndList(tabIndex)

    if self.currTabIndex == tabIndex then 
        return 
    end 
    self.currTabIndex = tabIndex
    self.ui.m_tabAll:setEnabled(tabIndex ~= HERO_TAB.HERO_TAB_ALL)
    self.ui.m_tabCombat:setEnabled(tabIndex ~= HERO_TAB.HERO_TAB_COMBAT)
    self.ui.m_tabDev:setEnabled(tabIndex ~= HERO_TAB.HERO_TAB_DEV)
    self.ui.m_tabSupport:setEnabled(tabIndex ~= HERO_TAB.HERO_TAB_SUPPORT)

    for k, v in pairs(self.m_btnArr) do
        if k == tabIndex + 1 then
            v:setColor(cc.c3b(251,235,187))
        else
            v:setColor(cc.c3b(140,147,153))
        end
    end
    --local  arr = arrayToLuaTable(getCanMarchHeroId())
    
    local HeroManager = require("game.hero.HeroManager")
    local heroTable = HeroManager.getHeroInfo()
    local ret = {}
    if heroTable == nil then
        return nil
    end
    local i = 1
    for k,v in pairs(heroTable) do
        if v ~= nil then
            ret[i] = k
            i = i + 1
            
        end
    end
    
    local arr = luaTableToArray(ret)
 
   self:updateHeroList(ret)
   Dprint("arr")
 --  arr = arrayToLuaTable(getCanMarchHeroId())
end

function HolyLandHeroSelectView:onExit()

end


function HolyLandHeroSelectView:isHeroSelected(id)
    local selfQueues = HolyLandController.getInstance():getSelfQueueInfos()
    for k, v in pairs(self.m_teamHeroId) do
        if v == id then
            return true
        end
    end
end

function HolyLandHeroSelectView:updateHeroList(arr)
    self.heroList = {}
    for key, value in pairs(arr) do
        -- body
        local herodata = HeroManager.getHeroInfoById(value)
        local excludes = {
            [HeroState.March] = true, -- 出征
            [HeroState.Captured] = true, -- 被俘虏
            [HeroState.Dead] = true, -- 死亡
        }
        if excludes[herodata.state] or herodata.obtain == false  then

        else
            local subtype = herodata["subtype"]
            if self.currTabIndex == HERO_TAB.HERO_TAB_ALL or  (not subtype) then 
                self.heroList[#self.heroList + 1] = value
            else 
                if subtype then 
                    if tonumber(subtype) == HERO_TAB.HERO_TAB_ALL or tonumber(subtype) == self.currTabIndex then 
                        self.heroList[#self.heroList + 1] = value
                    end 
                end 
            end 
        end
    end

    
    table.sort(self.heroList,function (v1,v2)
        return self:sortByType(v1,v2)
    end)

    self.m_tableView:reloadData()
end


function HolyLandHeroSelectView:sortByType(v1,v2)
    local herodata1 = HeroManager.getHeroInfoById(v1)
    local herodata2 = HeroManager.getHeroInfoById(v2)
    local level1 = herodata1.level
    local level2 = herodata2.level
    if level1 == level2 then
        return herodata1.subtype < herodata1.subtype
    end
    if level1 == nil then
        level1 = 0
    end
    if level2 == nil then
        level2 = 0
    end
    return level1 > level2
end

function HolyLandHeroSelectView:onCloseBtnClick()
    self:call("closeSelf")
end

function HolyLandHeroSelectView:initTableView()
	-- body

	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end


	local size = self.ui.m_infoList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.ui.m_infoList:addChild(self.m_tableView)
   -- self.m_tableView:reloadData()
   
end

function HolyLandHeroSelectView:numberOfCellsInTableView()
    return math.ceil(#self.heroList / 3)
end

function HolyLandHeroSelectView:numberOfGridsInCell()
    return 3
end

function HolyLandHeroSelectView:gridSizeForTable()
    return 150, 190
end

function HolyLandHeroSelectView:getHeroList()

end 
function HolyLandHeroSelectView:gridAtIndex(tab, idx)
    local luaIdx = idx + 1
    if luaIdx > #self.heroList then return end
    
    local cell = tab:dequeueGrid()
    local heroId = self.heroList[luaIdx]
 
    if not cell then 
        cell = HolyLandHeroSelectCell:create() 
        local function setSelect(heroId)
            -- body
            gNotifierCenter:trigger("msg_holyLand_selected_hero",heroId)
            self:call("closeSelf")
        end
        cell:setSelectFun(setSelect)
    end 
    local isSelect = self:isHeroSelected(heroId) or self.selectId == heroId
    cell:setData(heroId,isSelect)

	return cell
end


--------------------BattleDragonSelectCell-----------------------
function HolyLandHeroSelectCell:create()

    local view = HolyLandHeroSelectCell:new()
    utils.getExtendClass( "Template_ui" ):create(view,"HolyLandHeroSelectCell.ccbi",0,nil,true,nil)
	if view:initView() then
		return  view
	end 
    
   return nil 
end 

function HolyLandHeroSelectCell:setSelectFun(func)
    self.m_selectDelegate = func
end 

function HolyLandHeroSelectCell:setViewSelect(select)
  
end
function HolyLandHeroSelectCell:initView()

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end 


function HolyLandHeroSelectCell:setData(id,isCur,type)
   self.m_id = id
   self.isCur = isCur
   local herodata = HeroManager.getHeroInfoById(self.m_id)
   

   if  herodata then 

    --背景
    local heroType =  tonumber(herodata["type"] or 0)  

    if heroType > 0 then 
        local sprBG = DragonColor[heroType+1]
        local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
        if sf then
            self.ui.m_bg:setSpriteFrame(sf)
        end
    end 
    
    
   

    --名称
    local title = CCCommonUtilsForLua:call("getPropById",self.m_id,"title")

    self.ui.m_nameLabel:setString(getLang(title))
     
    --等级
    local   level = 1
    if  herodata["level"] then 
        self.ui.m_lvLabel:setString("Lv."..herodata["level"])
    end 
     
    --头像
     local picName = CCCommonUtilsForLua:call("getPropById",self.m_id,"pic")

     if (CCCommonUtilsForLua:isFunOpenByKey("hero_avatar_chuzheng")) then
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(self.m_id), "heroId")
        -- LuaController::getInstance()->fireEventRef("onHeroSkinEvent", "isHeroEquipSkin", &dict);
        require("game.hero.HeroSkinManager").getInstance():fireCommonEvent("isHeroEquipSkin", dict)

        local status = 0
        if (dict:objectForKey("isEquip")) then
            status = dict:valueForKey("isEquip"):intValue()
        end
        if(status == 1 and dict:objectForKey("skinId")) then
            picName = picName..dict:valueForKey("skinId"):getCString()
        end
    end

    local heroIcon = CCLoadSprite:call("getSF", picName..".png")
    if not heroIcon then 
          picName = "hero_head_1"
    end 
    local iconSpr = CCLoadSprite:createSprite(string.format("%s.png", picName))
    iconSpr:setScale(1.2)
    iconSpr:setAnchorPoint(ccp(0.5,0))
    self.ui.m_picNode:removeAllChildren()
    self.ui.m_picNode:addChild(iconSpr)
    
    --选中
    self.ui.m_yesSpr:setVisible(isCur)
    
    -- 设置子类
    if  herodata["subtype"] and self.ui.m_nodeSubType then 

        local subtype = tonumber(herodata) or 0
        if subtype > 0 then  
            local frameBg = CCLoadSprite:call("getSF", picName..".png")
            
            if frameBg then 
               local  sprBg = cc.Sprite:createWithSpriteFrame(frameBg)
               if sprBg then 
                self.ui.m_nodeSubType:addChild(sprBg)
               end 
            end 

            local frameIcon = CCLoadSprite:call("getSF", "newHero2_subtype_"..subtype..".png")

            if frameIcon then 
                local  sprIcon = cc.Sprite:createWithSpriteFrame(frameIcon)
               if sprIcon then 
                sprIcon:setScale(0.5)
                self.ui.m_nodeSubType:addChild(sprIcon)
               end 
            end 

        end 
    end 
    self.ui.m_useLab:setVisible(self:checkIsMarch())
    self.ui.m_infoNode:setPositionY(0)
    self.ui.m_pveInfoNode:setVisible(false)
   end 
end 




function HolyLandHeroSelectCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_bg, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 


function HolyLandHeroSelectCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if self.isCur then
        CCCommonUtilsForLua:call("flyHint", "", "", "已编队")
        return 
    end
    if self.m_selectDelegate then
        -- body
        self.m_selectDelegate( self.m_id)
    end
    
end

function HolyLandHeroSelectCell:checkIsMarch()
    local armyInfo = HolyLandController.getInstance():getSelfQueueInfos()
    local isUse = false --是否被编队
    for key, v in pairs(armyInfo) do
        local general = v.general and v.general.generalId 
        if tonumber(general) == tonumber(self.m_id) then
            isUse = true
            break
        end
    end
    return isUse
end

return HolyLandHeroSelectView