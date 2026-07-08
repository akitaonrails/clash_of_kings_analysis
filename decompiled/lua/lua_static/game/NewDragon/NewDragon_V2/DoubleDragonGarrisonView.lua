local DragonColor={
    [1]="BG_jinengkuang_bai.png",
    [2]="BG_jinengkuang_lv.png",
    [3]="BG_jinengkuang_lan.png",
    [4]="BG_jinengkuang_zi.png",
    [5]="BG_jinengkuang_cheng.png",
    [6]="BG_jinengkuang_jin.png",
}

local DoubleDragonGarrisonView = class("DoubleDragonGarrisonView",function ( )
	return PopupBaseView:create()
end)
DoubleDragonGarrisonView.__index = DoubleDragonGarrisonView

function DoubleDragonGarrisonView:create()
	local view = DoubleDragonGarrisonView.new()
	Drequire("game.NewDragon.NewDragon_V2.DoubleDragonGarrisonView_ui"):create(view,1)
	if view:initView() then
		return view
	end
end

function DoubleDragonGarrisonView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	--获取数据，处理
    self.ui.m_faqBtn:setVisible(CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon'))
	self:refreshView()	
	return true
end 

function DoubleDragonGarrisonView:refreshView( )
    self.ui.m_shouhuImg:setVisible(false)
    self.ui.m_shouchengImg:setVisible(false)
    self.ui.m_shouhuColorSprite:setVisible(false)
    self.ui.m_shouchengColorSprite:setVisible(false)

	--self.ui.m_shopListView
	self.m_data = {}

    local obtainDragon = {}
    local uuidTbl = DragonController:call("getDragonTotalUuid")
    self.shouhuUuid = ""
    self.shouchengUuid = ""
    for i=1,#uuidTbl do
        local dragonInfo = DragonController:call("getDragonInfoByUuid", uuidTbl[i])
        if dragonInfo ~= nil then
            local baseId = dragonInfo:call("getBaseId")
            local order = dragonInfo:call("getOrder")
            obtainDragon[baseId] = 1
            self.m_data[#self.m_data + 1] = { uuid = uuidTbl[i], baseId = baseId, obtain = 1, order = order}
        end

         --查找守护龙 显示头像
         local flag = tonumber(dragonInfo:call("getUseFlag")) --当前龙是否使用中:0:未激活;1:激活中
         local buildUuid = dragonInfo:call("getBuildingUuid")
         if flag == 1 then

            if buildUuid == "" then 
                local name = dragonInfo:call("getName")
                self.shouhuName = getLang(name)
                self.shouhuUuid = uuidTbl[i]
            else
                local name = dragonInfo:call("getName")
                self.shouchengName = getLang(name)
                self.shouchengUuid = uuidTbl[i]
            end
            
            local picName = dragonInfo:call("getHeadPic")
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(picName)
            if (sf) then
                if buildUuid=="" then 
                    self.ui.m_shouhuImg:setVisible(true)
                    self.ui.m_shouhuImg:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
                    -- self.ui.m_shouhuImg:setScale(1)
                else
                    self.ui.m_shouchengImg:setVisible(true)
                    self.ui.m_shouchengImg:setSpriteFrame(CCLoadSprite:call("loadResource", picName))
                    -- self.ui.m_shouchengImg:setScale(1.1)
                end
                -- CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_iconSprite, 100, true)
            end

            --切换底色
            local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color"))
            local sprBG = DragonColor[color+1]
            local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
            if sf then
                if buildUuid=="" then 
                    self.ui.m_shouhuColorSprite:setVisible(true)
                    self.ui.m_shouhuColorSprite:setSpriteFrame(sf)
                    self.ui.m_shouhuColorSprite:setScale(1.1)
                else
                    self.ui.m_shouchengColorSprite:setVisible(true)
                    self.ui.m_shouchengColorSprite:setSpriteFrame(sf)
                    self.ui.m_shouchengColorSprite:setScale(1.1)
                end
            end
         end
    end

    self.ui.m_shouhuLabel:setString( getLang("550073") ) --550073=驻守龙
    self.ui.m_shouchengLabel:setString( getLang("52512720") ) --52512720=护城龙

    CCSafeNotificationCenter:postNotification("UpdateGarrisonDragonState")
    --未获取
    -- local dragonTotalVec = CCCommonUtilsForLua:getGroupByKey("dragon_base")
    -- if dragonTotalVec ~= nil then
    --     for k,v in pairs(dragonTotalVec) do
    --         local isOn = CCCommonUtilsForLua:call("isPropOnById", tostring(k))
    --         if isOn and obtainDragon[k] == nil then
    --             local order = tonumber(CCCommonUtilsForLua:call("getPropById", k, "order"))
    --             self.m_data[#self.m_data + 1] = { uuid = "", baseId = k, obtain = 0, order = order, baseInfo = v}
    --         end
    --     end
    -- end

    --是否获得 闲置中>装备中 品质 等级
    function sort(a,b)
        local a_dragonInfo = DragonController:call("getDragonInfoByUuid", a.uuid)
        local b_dragonInfo = DragonController:call("getDragonInfoByUuid", b.uuid)
        if a_dragonInfo ~= nil and b_dragonInfo ~= nil then
            local a_state = a_dragonInfo:call("getState")
            local b_state = b_dragonInfo:call("getState")
            local a_level = tonumber(a_dragonInfo:call("getLevel"))
            local b_level = tonumber(b_dragonInfo:call("getLevel"))
            if a_level == b_level then
                return tonumber(a_state) > tonumber(b_state)
            else
                return a_level > b_level
            end
        end
        return a.order < b.order
    end
    table.sort(self.m_data, sort)
     self.ui:setTableViewDataSource("m_ListView", self.m_data)

end

function DoubleDragonGarrisonView:onCancelActiveClick()
    if self.shouhuUuid == nil or self.shouhuUuid == "" then 
        return
    end

    local dialog = getLang("52512723", self.shouhuName) --  - 52512723=确认取消{0}作为驻守龙？
    local uuid = self.shouhuUuid
    local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
        local dict = CCDictionary:create()
        dict:setObject(CCString:create(uuid),"DragonUid")
        DragonController:call("dragonCancelGarrisonForLua",dict)
    end ), false)
end

function DoubleDragonGarrisonView:onCancelActiveBuildClick()
    if self.shouchengUuid == nil or self.shouchengUuid == "" then 
        return
    end
    local dialog = getLang("52512724", self.shouchengName) --   - 52512724=确认取消{0}作为护城龙？
    local uuid = self.shouchengUuid
    local dialogView = YesNoDialog:call("showYesDialog", dialog,false,cc.CallFunc:create(function() 
        DragonController:call("cancelBuildGarrison", uuid)
    end ), false)
end

function DoubleDragonGarrisonView:registerGuide()
	LuaScriptGuideController:getInstance():addUI("Dragon_Garrison",self.ui.m_pNodeGarrisonGuide)
	LuaScriptGuideController:getInstance():addUI("Dragon_Defend",self.ui.m_pNodeDefendGuide)

end 

function DoubleDragonGarrisonView:onEnter()
    self:setTitleName(getLang("4200138"))
    self.ui.m_titleTxt:setString(getLang("4200138"))
	local function refresh()
		self:refreshView()
	end
	local handler = self:registerHandler(refresh)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.DragonGarrisonView.refresh")
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_DRAGON_REFRESH_VIEW")
    if isFunOpenByKey("onNostalgicDragon") then 
       self:registerGuide()
    end 
   
end

function DoubleDragonGarrisonView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.DragonGarrisonView.refresh")
end


function DoubleDragonGarrisonView:onBackBtn()
	self:closeSelf()
end


function DoubleDragonGarrisonView:onFaqClick()
    LuaController:call("showFAQ","2020")
end
return DoubleDragonGarrisonView