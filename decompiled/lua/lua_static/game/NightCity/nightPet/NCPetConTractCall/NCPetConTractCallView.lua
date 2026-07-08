--宠物契约召唤界面
local NCPetConTractCallView = class("NCPetConTractCallView", PopupBaseView)
local NCPetGuideCtl = require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance()
local PAR_TYPE = {
    COMMON = 1,--普通粒子
    SPECIAL = 2,--特殊粒子
}
function NCPetConTractCallView:create(itemId)
    local view = NCPetConTractCallView.new(itemId)
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPet_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightPetExt_face")
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallView_ui"):create(view, 1)
    if view:initView() then return view end
end

function NCPetConTractCallView:ctor(itemId)
    self.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
   self.curItemId = itemId or ""
end

function NCPetConTractCallView:initView()
    self.ctrl:sortItems()
    self.ui.m_titleTxt:setString(getLang("52236984"))
    --设置选择列表
    local len = math.min(#self.ctrl.itemIds,5)
    local width =  len * 120 
    self.ui.m_tbSelectItem:setContentSize(cc.size(width,140))
    --布局：1个居中，2个靠左，3个及以上保持居中
    local posX
    if len == 2 then
        posX = 320 - width + 50
    else
        posX = 320 - width/2
    end
    self.ui.m_tbSelectItem:setPositionX(posX)
    local TableViewSmoker = Drequire("Editor.TableViewSmoker")
    TableViewSmoker:createView(self.ui, "m_tbSelectItem", "game.NightCity.nightPet.NCPetConTractCall.NCPetConTractSelectItem", 0, 5, "NCPetConTractSelectItem")
    self.ui.m_tbSelectItem:registerScriptHandler(function(tab, cell) self:tableSelectItemTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.ui.m_tbSelectItem:setDelegate()
    self.ui:setTableViewDataSource("m_tbSelectItem",  self.ctrl.itemIds)
    --首次解锁特效
    self.ctrl:consumeFirstUnlockItemIds()
    self:refreshBoxRedPoint()
    return true
end
--限定活动界面
function NCPetConTractCallView:initLimitUI()
    local data = self.ctrl.limitData
    if table.isNilOrEmpty(data) then 
        return
    end
    self.ctrl:sortItems()
    self.ui:setTableViewDataSource("m_tbSelectItem",  self.ctrl.itemIds)
    --首次解锁特效
     self.ctrl:consumeFirstUnlockItemIds()
    self:refreshBoxRedPoint()
    local limitView = Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractLimitView"):create(data)
    if limitView then
       self:addChild(limitView)
       self.limitView = limitView
       self:refreshUI()
    end
end
function NCPetConTractCallView:tableSelectItemTouched(tab, cell)
    if cell then
        local itemId = cell:getItemId()
        --解锁检查
        if not self.ctrl:isStoneUnlocked(itemId) then
            return
        end
        local isLimit,isSpecial =  self.ctrl:isLimitSpecial(itemId)
        if not isLimit and isSpecial then
            LuaController:flyHint("", "", getLang("690313")) 
            return
        end
        if  not self.ctrl:isItemEnough(itemId,1) then
            return
        end
        if  self.curItemId == itemId then return end
        self.curItemId = cell:getItemId() 
        self:refreshUI()
        
    end
end
function NCPetConTractCallView:setAni(aniName,isRepeat,isSpecial)
    --添加动画
    if not  self.ani then
        self.ani = utils.createSpine( 'NightPetSpine' )
        if  self.ani then
            self.ui.m_nodeAni:removeAllChildren()
            self.ui.m_nodeAni:addChild( self.ani)
        end
    end
    if isRepeat == nil then
        isRepeat = true
    end
   
    if self.ani then
        self.ani:setAnimation(0, aniName, isRepeat)
    end
    if aniName == "animation_2_loop" then
        local type = isSpecial and PAR_TYPE.SPECIAL or PAR_TYPE.COMMON
        self:showPar(type,true)
    end
end
--展示粒子 
function NCPetConTractCallView:showPar(type,isVisible)
    if not self.par then
        self.par = {}
    end
    for k,v in pairs(PAR_TYPE) do
        if  self.par[v] then
            self.par[v]:setVisible(false)
        end
    end
    if not self.par[type] then

    local list = {{"stoneofcontract_lizi1.plist","stoneofcontract_lizi2.plist","stoneofcontract_lizi3.plist"},
    {"pets_stone_1.plist","pets_stone_2.plist","pets_stone_3.plist","pets_diandian.plist"}}
        local params = {}
        params.tblParticles = list[type]
        params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
        params.isCreateNewParNode = true
        params.scale =1
        self.par[type] = createParticlesNode(params)
        self.par[type]:setPosition(cc.p(-12,100))
        self.ui.m_nodeAni:addChild(self.par[type])
    end
    self.par[type]:setVisible(isVisible)
end
function NCPetConTractCallView:refreshUI()
    local cnt = getToolCount(self.curItemId)
    if cnt == 0 then
        self.curItemId = ""
    end
    self.ui.m_nodeSelect:setVisible(self.curItemId ~= "")
    self.ui.m_btnSelect:setVisible(self.curItemId == "")
    self.ui.m_btnCall:setEnabled(true)
    self.ui.m_btnCallTen:setEnabled(true)
    
    local limitData =  self.ctrl.limitData
   
    if self.curItemId ~= "" then
        local icon =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.curItemId,"icon")
        local pic = icon..".png"
        local pic1 = icon.."_1.png"
        local sf = CCLoadSprite:call("getSF",  pic1)
        self.ui.m_sprSelectItem:setSpriteFrame(sf)
        self.ui.m_sprSelectItem1:setSpriteFrame(CCLoadSprite:call("getSF",  pic))
        self.ui.m_lbItemNum:setString(getLang("52237119",getToolCount(self.curItemId)))
        local name =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.curItemId,"name")
        self.ui.m_lbItemName:setString(getLang(name))
        --判断是否是活动限定的石头
        local isLimit,isSpecial = self.ctrl:isLimitSpecial(self.curItemId)
        local _,petData = self.ctrl:getLimitActConfig(self.curItemId)
        self.ui.m_nodeReward:setVisible(isLimit == false or not petData)
        if  self.limitView   then
            --活动期间的道具 是否配置了展示的宠物
           
            self.limitView :setDownVisible(isLimit and petData ~= nil)
            if isLimit and petData then
                self.limitView:refreshPet(petData)
            end
        end
        --概率奖励
        local rewardData = self.ctrl.rewardPool[self.curItemId].rewards
        self.ui:setTableViewDataSource("m_tbReward",rewardData)

        --石头完成动画
        self:setAni("animation_2_loop",nil,isSpecial)
        self.ui.m_DrawOneNode:setVisible(true)
        self.ui.m_DrawTenNode:setVisible(true)
        self.ui.m_DrawOneCostPic:setSpriteFrame(CCLoadSprite:call("getSF",  pic))
        self.ui.m_DrawOneCostNum:setString("1")
        self.ui.m_DrawTenCostPic:setSpriteFrame(CCLoadSprite:call("getSF",  pic))
        self.ui.m_DrawTenCostNum:setString("10")
    end

    self.ui.m_btnCall:setEnabled(self.curItemId ~= "" )
    self.ui.m_btnCallTen:setEnabled(self.curItemId ~= "" )
    local isLimitDownVisible = self.limitView and  self.limitView:isDownVisible()
    self.ui.m_lbTip:setVisible(self.curItemId == "" and not isLimitDownVisible )
    --按钮位置
    local y = (self.curItemId ~= "" or    isLimitDownVisible ) and 109 or 200
    self.ui.m_btnCall:setPositionY(y)
    self.ui.m_btnCallTen:setPositionY(y)
    self.ui.m_nodeReward:setPositionY(20)
end



--奖励
function NCPetConTractCallView:onClickBtnReward()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractRewardView"):create()
    PopupViewController:addPopupView(view)
end
--单次召唤
function NCPetConTractCallView:onClickBtnCall()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if not self.ctrl:isItemEnough(self.curItemId,1) then
        return
    end
    self.ui.m_btnCall:setEnabled(false)
 
    local function callback()
         self:popResultView(1)
    end
    self.ctrl:reqCall(self.curItemId,1,callback)
    NCPetController:getInstance():setDelayShowPowerLevel(true)
end

--十次召唤
function NCPetConTractCallView:onClickBtnCallTen(  )
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if not self.ctrl:isItemEnough(self.curItemId,10) then
        return
    end
    self.ui.m_btnCallTen:setEnabled(false)
   local function callback()
        self:popResultView(10)
   end
    self.ctrl:reqCall(self.curItemId,10,callback)
    NCPetController:getInstance():setDelayShowPowerLevel(true)
end
function NCPetConTractCallView:popResultView(num)
    local data = {itemId = self.curItemId,num = num}
    local view = Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractResultView"):create(data)
    PopupViewController:addPopupInView(view)
end


function NCPetConTractCallView:onClickBtnSelect()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --弹出选择界面
    local isVisible = self.ui.m_selectItem:isVisible()
    self.ui.m_selectItem:setVisible(not isVisible)
    if not isVisible then
        --展开选择面板时，触发首次解锁动画
        for i = 0, #self.ctrl.itemIds - 1 do
            local cell = self.ui.m_tbSelectItem:cellAtIndex(i)
            if cell then
                cell:setFirstAnimation()
            end
        end
    end
end
function NCPetConTractCallView:onClickHelp()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52237036"),{title = getLang("52237034")})
	PopupViewController:addPopupView(view)
end
--左上角宝箱红点：有首次解锁的石头时显示
function NCPetConTractCallView:refreshBoxRedPoint()
    local hasFirstUnlock = false
    local lookup = self.ctrl.firstUnlockLookup
    if lookup then
        for _ in pairs(lookup) do
            hasFirstUnlock = true
            break
        end
    end
    if self.ui.m_boxRedPoint then
        self.ui.m_boxRedPoint:setVisible(hasFirstUnlock)
    end
end
function NCPetConTractCallView:onExit()
    if self.entry then
        self:getScheduler():unscheduleScriptEntry(self.entry)
    end
    unregisterScriptObserver(self, "NCPetConTractCall_refreshBoxRedPoint")
end
function NCPetConTractCallView:onEnter()
    self:setAni("animation_1_static")
    
    self:refreshUI()
    --监听奖励界面页签点击，同步刷新宝箱红点
    registerScriptObserver(self, self.refreshBoxRedPoint, "NCPetConTractCall_refreshBoxRedPoint")
    if CCCommonUtilsForLua:isFunOpenByKey("night_pet_call_limit_act") then
        --请求限定活动界面数据
        self.ctrl:reqLimitActData(function ()
            self:initLimitUI()
        end)
    end

end

function NCPetConTractCallView:getGuideNode(key)
     if key == "LUA_btn_NightPetCallOne" then
        return self.ui.m_btnCall
     end
end

return NCPetConTractCallView
