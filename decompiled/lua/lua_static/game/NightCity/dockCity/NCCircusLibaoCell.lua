--永夜马戏团 礼包cell
local AdCellSize = cc.size(640, 570)
local superClass = Drequire("game.LiBao.LibaoCommonView_V1")
local NCCircusLibaoCell = class("NCCircusLibaoCell",superClass)

local NCCircusPetSkill =  class("NCCircusPetSkill",cc.Node)
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local PET_SKILL_POS = {ccp(-182,50),ccp(-64,134),ccp(133,94),ccp(207,-36)}
function NCCircusLibaoCell:create( param,uiIns,libaoList )
    libaoList =  require('game.NightCity.dockCity.NCCircusCtl').getInstance():getLibao()
    param.ccbi = "ccbi/NCCircusLibaoCellUp.ccbi"
    local view =  self:pre_create(param,uiIns,libaoList)
    view:initUI()
    return view
end

function NCCircusLibaoCell:initUI()
 
    self.m_lb1:setString(getLang("102162"))
    self.m_downBaseNode:setVisible(false)
    self.m_titleBg:setVisible(false)
    self.m_upDesLabel:setVisible(false)
    --礼包列表不显示
    self.m_downBaseNode:setVisible(false)
    --礼包购买按钮
    self.m_down_nodeccb:setPosition(ccp(320,self:getContentSize().height - 550))
   
end
function NCCircusLibaoCell:setSomeUIVisible(is)
    self.m_nodeUI:setVisible(is)
    self.m_nodePet:setVisible(true)
    local tab_comp = self:getChildByTag(self.m_tabTag_)
    if tab_comp then
        tab_comp:setVisible(is)
    end
end
function NCCircusLibaoCell:setTableView(  )
    local exItems = nil
    self.m_itemListTbl,exItems = LibaoCommonFunc.getGoldItemList_modifyLibaoV1(self.itemData, true)
    for k,v in pairs(self.m_itemListTbl) do 
        v.libaoId = self.libaoId
    end
    local listViewSize = self.m_infolistNode:getContentSize()
    listViewSize = cc.size(listViewSize.width, listViewSize.height - 20)
    
    if self.itemData.options then
        -- 存在组合礼包
        local tmpItemData =  self.itemData
        tmpItemData.libaoId = self.libaoId
        table.insert(self.m_itemListTbl, 1, {type = 100, itemData = tmpItemData})
    end
    local size = self:getContentSize()
    
 
    self:refrehReward(self.m_itemListTbl,self.itemData.name)
    self:refreshNCPet(self.itemData.para12)
    self:setExItems(exItems)
    self.m_exItemBg:setVisible(not table.isNilOrEmpty(exItems))
end
function NCCircusLibaoCell:refrehReward(itemListTbl,name)
    self.libaoName = getLang(name)
    self.itemListTbl = itemListTbl
    self.m_nodeReward:removeAllChildren()
    local len = math.min(2,#itemListTbl)
    local size = 70
    for i = 1,len do
        local itemData =itemListTbl[i]
        local goods_icon = utils.makeGoodsIcon(itemData.itemId,itemData.num,nil,{"NCCircus_bg_kapaidi.png",
        size - 20,1,{cc.c3b(255, 255, 255),14} })
        self.m_nodeReward:addChild(goods_icon)
        goods_icon:setPositionX(size /2 + size*( i - 1))
        local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
        --icon_bg:setVisible(false)
        --文字黑底
        local bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
        bg:setAnchorPoint(cc.p(1,0))
        bg:setPosition(ccp(size / 2 -10 , -size / 2 + 10 ))
        bg:setColor(cc.c3b(0,0,0))
        bg:setFlipX(true)
        bg:setScale(1,0.8)
        goods_icon.m_sprNode:addChild(bg)
    end
    local moreLen  = #itemListTbl > 2 and  len + 1 or  len
    --更多
    self.m_nodeReward:setPositionX(320 - size * moreLen/2)
    self.m_sprMore:setVisible( #itemListTbl > 2)
    self.m_sprMore:setPositionX(self.m_nodeReward:getPositionX() + size * 2 + size/2 )
end
function NCCircusLibaoCell:refreshNCPet(para12)
    self.m_nodePet:removeAllChildren()
    self.m_nodeSkill:removeAllChildren()
    --魔宠配置
   -- para12 = "1|52260941|1|3;10"
    if string.isNilOrEmpty(para12) then return end
    local petConfig = string.split(para12,"|")
    if petConfig[1] == "2" then
        --道具礼包
        CCLoadSprite:call("loadDynamicResourceByName", "goods")
        local pic = CCLoadSprite:createSprite(petConfig[2]..".png")
        --pic:setPositionY(150)
        self.m_nodePet:addChild(pic)
        self:serPosScale(pic,petConfig)
        return
    end
    local petId = petConfig[2]
    local petModel = NCPetController:getInstance():getPetModel()
    local petInfo = petModel:getPetListInfo(petId)
    local baseConfig = petInfo.baseConfig
    --spine
    local aniNode = NCPetBaseInfo:getPetAnimation(baseConfig)
    self.m_nodePet:addChild(aniNode)
    self:serPosScale(aniNode,petConfig)
     --技能
    local size = 64
    local width = 0
    local  petObj = {baseConfig = baseConfig}
    local skillGroup = petModel:getPetSkillList(petObj)
    local skillInfos = skillGroup[1]
    for i,v in ipairs(skillInfos) do
        local skill = NCCircusPetSkill:create(v.groupConfig)
        self.m_nodeSkill:addChild(skill)
       
        skill:setPositionX(width)
        width = width + size 
    end
   
    --是否有军团技能
    local armySkillObj = petModel:getArmySkill(petObj)
    local openArmySkill = NCPetController:getInstance():isOpenArmySkill() and armySkillObj~= nil
   
    if openArmySkill then
        local configModel = NCPetController:getInstance():getConfigModel()
        local groupId = armySkillObj.groupId
        local groupConfig = configModel:getNightPetSkillGroupById(groupId)
        local skill = NCCircusPetSkill:create(groupConfig,petId)
        self.m_nodeSkill:addChild(skill)
       
        skill:setPositionX(width)
        width = width + size 
    end
    self.m_nodeSkill:setPositionX(320 - width/2)
end
function NCCircusLibaoCell:serPosScale(aniNode,petConfig)
    if not string.isNilOrEmpty(petConfig[3]) then
        aniNode:setScale(tonumber(petConfig[3]))
    end
    if not string.isNilOrEmpty(petConfig[4]) then
        local pos = string.split(petConfig[4],";")
        aniNode:setPosition(ccp(tonumber(pos[1]),tonumber(pos[2])))
    end

end
function NCCircusLibaoCell:onClickBtnMore() 
    local moreView  = Drequire('game.NightCity.dockCity.NCCircusMoreView'):create(self.itemListTbl, self.libaoName)
    PopupViewController:addPopupView(moreView)
end
function NCCircusLibaoCell:refreshGroupTab(  )

    local param = self.m_param
    local curIdx = param.index + 1
    local childTag = self.m_tabTag_
    local tab_comp = self:getChildByTag(childTag)

    -- 为什么要这样存? 因为每次 tab_comp 都是删除后创建的
    if tab_comp then
        self:removeChildByTag(childTag)
        tab_comp = nil
    end

    if not self:isEnableGroupTabBtn() then
        return
    end

    local _,ori_showIndex = table.find(self.m_sameGroupData,function ( cur )
        return cur.id == param.itemData.id
    end)
    
    if not tab_comp then
        tab_comp = Drequire("game.LiBao.LibaoGroupBtn").create(
            self:initExchangeInfo(),handler(self,self.handleBtnClick),{
                t_heigth = 460,
                itemTabCellSize = cc.size(143, 44),
                ccbiURL = "NCCircusLibaoGroupBtn.ccbi"
            },ori_showIndex)
        tab_comp:setCompPosition(self.m_uiIns and self.m_uiIns.m_tagBtnOriPos or cc.p(568,50))
        tab_comp:setTag(childTag)
        self:addChild(tab_comp)

        tab_comp:setCurShow(ori_showIndex)
        if self.m_uiIns and self.m_uiIns.m_needAdaptForItemGet then
            self:adaptForItemGetMethodView()
        end

        self:adaptForXS({{node=tab_comp,offy=Cocos_iPhoneXBottomSpace}})
        tab_comp:setPosition(ccp(486,self:getContentSize().height - 500))
    end
end
function NCCircusLibaoCell:getLuaPackDown()
    
end
function NCCircusLibaoCell:initDownNodeInfo()
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/NCCircusLibaoCellDown.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        -- print("LibaoCommonView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = nodeccb,hideNodeName = "m_pNodeBPayRoot",parent = self,fontSize = 36})

    if  self.payButton then 
        self.m_down_nodeccb = self.payButton
        self.payButton:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(self.payButton)
    else 
        self.m_down_nodeccb = nodeccb
        self.m_down_nodeccb:setPosition(cc.p(self.viewSize.width*0.5, self.offsetForPhoneX))
        self:addChild(nodeccb)
    end 

    -- self.payButton = Drequire("game.LiBao.BullionPayment.NewPaymentButton"):create({rootNode = self.m_newPriceLabel ,hideNodeName = "m_newPriceLabel",parent = self})
    --self:addChild(nodeccb)
   -- self.m_down_nodeccb = nodeccb
   -- nodeccb:setPosition(cc.p(self.viewSize.width*0.55, self.offsetForPhoneX))
    local downHeight = self.m_nodeBuy:getContentSize().height

    if self.showType == 2 then
        -- 瀑布流方式，增加查看更多按钮
        local baseNode = cc.Node:create()
        self.m_nodeBuy:addChild(baseNode)
        baseNode:setPosition(cc.p(320, 130))

        local pic = CCLoadSprite:call("createSprite", "Activities_frame05.png")
        baseNode:addChild(pic)
        local txt = cc.Label:create()
        txt:setString(getLang("115331"))
        txt:setSystemFontSize(22)
        baseNode:addChild(txt)
        local menuItem = cc.ControlButton:create()
        menuItem:setPreferredSize(cc.size(150, 35))
        menuItem:setEnabled(true)
        menuItem:addHandleOfControlEvent(function(eventName,sender)
            self:onTouchMoreBtn()
        end, CCControlEventTouchUpInside)
        baseNode:addChild(menuItem)

        downHeight = downHeight + 56
    end

    local listHeight = self.viewSize.height + self.m_infolistNode:getPositionY() - AdCellSize.height - downHeight
    self.m_infolistNode:setContentSize(cc.size(self.viewSize.width, listHeight))
    self:addTableViewBg()
    self:applyMidLocalization()
    local img = CCLoadSprite:call("createScale9Sprite", "Hospital_an.png")
    img:setContentSize(cc.size(self.viewSize.width, listHeight))
    img:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))
    self.m_infolistNode:addChild(img, -1)

    if self.showType ~= 2 then
        local touchLayer = cc.Layer:create()
        self.m_infolistNode:addChild(touchLayer, -1)
        touchLayer:setContentSize(cc.size(self.viewSize.width, listHeight))
        touchLayer:setPosition(cc.p(self.viewSize.width*0.5, listHeight*0.5))

        local function onTouch(eventType, x, y)  
            if eventType == "began" then  
                -- 只为了吞消息，避免上下滑动时还左右滑动。。
                return self:onTouchBegan(x, y)
            end
        end
        touchLayer:setTouchEnabled(true)
        touchLayer:registerScriptTouchHandler(onTouch)
        touchLayer:setSwallowsTouches(true)
        self.m_touchLayer = touchLayer
    end
end

function NCCircusLibaoCell:applyLiBaoBgBtnLocalization()
end
function NCCircusLibaoCell:addTableViewBg(  ) end
function NCCircusLibaoCell:applyMidLocalization(  ) end
function NCCircusLibaoCell:onTouchBegan( x,y )
    local winsize = cc.Director:getInstance():getIFWinSize()
    if y > winsize.height - 630 then
        return false
    end
    return true
end

function NCCircusLibaoCell:onEnter(  )
    local _ = superClass.onEnter and superClass.onEnter(self)
end

function NCCircusLibaoCell:onExit(  )
    local _ = superClass.onExit and superClass.onExit(self)
end


--NCCircusPetSkill-----------------------------
function NCCircusPetSkill:create(groupConfig,petId)
    local view = NCCircusPetSkill.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCCircusPetSkill.ccbi",0,nil,true,{"onClickBtnSkill"})
    view:initView(groupConfig,petId)
    return view
end
function NCCircusPetSkill:initView(groupConfig,petId)
    self.groupConfig = groupConfig
    self.petId = petId
    NCPetBaseInfo:setPetSkillIcon( self.ui.m_sprSkill, groupConfig)
    CCCommonUtilsForLua:call('setSpriteMaxSize',  self.ui.m_sprSkill, 60, true)
end
function NCCircusPetSkill:onClickBtnSkill()
    if  self.petId then
        local view = Drequire('game.NightCity.nightPet.view.NCPetArmySkillDetail'):create( self.petId)
        PopupViewController:addPopupView(view)
    else
         -- 详情
    -- 102539=技能
    local view = Drequire('game.NightCity.nightPet.view.NCPetDialog'):create({title = getLang('102539')})
    local   petSkillObj = {
            groupId =  self.groupConfig.id,
            level = '1'
        }
    
    view:showPetSkillDesc(petSkillObj)
    PopupViewController:addPopupView(view)
    end
end
return NCCircusLibaoCell
