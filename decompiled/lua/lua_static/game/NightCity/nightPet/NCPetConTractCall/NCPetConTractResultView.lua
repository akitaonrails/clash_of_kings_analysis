--宠物契约 结果界面
local NCPetConTractResultView = class("NCPetConTractResultView", PopupBaseView)
local NCPetConTractResultCell =  class("NCPetConTractResultCell", cc.Node)
function NCPetConTractResultView:create(data)
    local view = NCPetConTractResultView.new(data)
   
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractResultView_ui"):create(view, 0)
    if view:initView() then return view end
end

function NCPetConTractResultView:ctor(data)
    self.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
    
    self.rewardData =  self.ctrl.resultData
   --有特殊奖励
    self.specialData = self.ctrl.pets
    self.showSpecialNum = 0 
    self.num = data.num
    self.curItemId = data.itemId
  
    --self:test()
end
function NCPetConTractResultView:test()
    self.rewardData = {}
    self.specialData = {}
    table.insert(self.rewardData,{petId = "52260936"})
    for i=1,10 do
        local data = {type = "7",value = {itemId = "214242",count = 1}}
        table.insert(self.rewardData,data)
    end
    self.specialData = {{petId = "52260936"}}
end
function NCPetConTractResultView:initView()
 
   self:showSpecialItem()
   
   return true
end
function NCPetConTractResultView:setAni()
    --添加动画
    if not self.aniYun then
        self.aniYun = utils.createSpine( 'NightPetYun', "animation_4_yun" )
        if  self.aniYun then
            self.ui.m_nodeAni:addChild( self.aniYun)
        end
    end
   
    if not self.ani then
        self.ani = utils.createSpine( 'NightPetSpine' )
        if  self.ani then
            self.ui.m_nodeAni:addChild( self.ani)
        end
    end
    if  self.ani then
        self.ani:setAnimation(0, "animation_4", false)
    end
end
function NCPetConTractResultView:showSpecialItem()
    self:setAni()
    if  self.showSpecialNum >= #self.specialData then
        self.showSpecialNum = 0
        self:showItems()
        return
    end
    self.showSpecialNum = self.showSpecialNum + 1

      --创建特殊奖励
    local info = self.specialData[self.showSpecialNum]
    if not info then
       self:showItems()
       return 
    end
  
    self.ui.m_nodeCommon:setVisible(false)
    self.ui.m_nodeSpecial:setVisible(true)
    self.ui.m_lbExist:setVisible(info.isExist == true)
    self.ui.m_nodepet:removeAllChildren()
    local NCPetTrainningPetItem = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetItem")
    local petInfo =  self.ctrl.petModel:getPetObjById(info.petId)
    local pet = NCPetTrainningPetItem:create()
    pet:setAnchorPoint(ccp(0.5, 0.5))
    pet:refreshCell(petInfo)
    self.ui.m_nodepet:addChild(pet)
    self.ui.m_nodepet:setScale(  0.8)
    self.ui.m_nodepet:stopAllActions()
    self.ui.m_nodepet:runAction(cc.Sequence:create(
        cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, 1))
	))

end

function NCPetConTractResultView:showItems()
    self.ui.m_nodeItems:removeAllChildren()
    local width = 120
    local height = 150
    local lineNum = 5
    local size = sizen(self.rewardData)
    if size== 0 then return end
    self.ui.m_nodeSpecial:setVisible(false)
    self.ui.m_nodeCommon:setVisible(true)
    local index = -1
    for i,v in ipairs(self.rewardData) do
        local item = NCPetConTractResultCell:create(v)
        index = index + 1
		local x = math.floor(index % lineNum) * width
		local y = math.floor(index / lineNum) * -height
		item:setPosition(ccp(x, y))
		item:showAnim(size, index)
		self.ui.m_nodeItems:addChild(item)

        if size == 1 then
           item:setPosition(ccp(225, -128))
        end
    end
  
    local againBtnTitle =  self.num == 1 and "52237136" or "52237137"
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAgain,getLang(againBtnTitle))

    local icon =  CCCommonUtilsForLua:call("getPropByIdGroup","goods",self.curItemId,"icon")
    local pic = icon..".png"
    self.ui.m_DrawTenCostPic:setSpriteFrame(CCLoadSprite:call("getSF",  pic))
    self.ui.m_DrawTenCostNum:setString(self.num.."")
end
function NCPetConTractResultView:onClickBtnJump()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:showSpecialItem()
end
function NCPetConTractResultView:onClickBtnAgain()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --判断道具是否够用
    if not self.ctrl:isItemEnough(self.curItemId,self.num) then
        return
    end
    self.ctrl:reqCall(self.curItemId,self.num,function ()
        self.rewardData =  self.ctrl.resultData
        --有特殊奖励
        self.specialData = self.ctrl.pets
        self.showSpecialNum = 0
        self:showSpecialItem()
    end)
end
function NCPetConTractResultView:onClickBtnOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("goBackPopupView")
end
function NCPetConTractResultView:onClickBtnClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
 end
function NCPetConTractResultView:onEnter()
    self:setTitleName(getLang("52236984"))
 
    registerScriptObserver(self, self.refreshUI, "NCPetTrainningPetCell_select")
    
end

function NCPetConTractResultView:onExit()
   unregisterScriptObserver(self, "NCPetTrainningPetCell_select")
   NCPetController:getInstance():setDelayShowPowerLevel(false)
   NCPetController:getInstance():showPowerLevel()
end
function NCPetConTractResultView:getGuideNode(key)
    if key == "LUA_btn_NightPetCallOK" then
       return self.ui.m_btnOK
    elseif key == "LUA_btn_NightPetCallJump" then
       return self.ui.m_btnJump
    end
end
------------------NCPetConTractResultCell----------------------
function NCPetConTractResultCell:create(info)
    local cell = NCPetConTractResultCell.new()
    utils.getExtendClass( "Template_ui" ):create(cell,"NCPetConTractResultCell.ccbi",0,nil,true, {})
    if cell:initCell(info) then return cell end
end
function NCPetConTractResultCell:initCell(info)
   self.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl").getInstance()
   self.ui.m_nodeIcon:removeAllChildren()
    if info.petId  then
        --宠物
        local NCPetTrainningPetItem = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetItem")
        local petInfo =  self.ctrl.petModel:getPetObjById(info.petId)
        local pet = NCPetTrainningPetItem:create()
        pet:setAnchorPoint(ccp(0.5, 0.5))
        pet:setScale(0.8)
        pet:refreshCell(petInfo)
        self.ui.m_nodeIcon:addChild(pet)
    else
        --道具
        local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
		item:refreshCell(info)
		item:setAnchorPoint(ccp(0.5, 0.5))
		item:setScale(1.5)
		self.ui.m_nodeIcon:addChild(item)
        --LibaoCommonFunc.createItemInfoShow(info, self.ui.m_nodeIcon, 76, nil, nil, nil, true)
    end
    return true
end
function NCPetConTractResultCell:showAnim(size,index)
    self.ui.m_nodeIcon:setVisible(false)
    self.ui.m_labelCount:setVisible(false)
    self.ui.m_labelName:setVisible(false)
    self.ui.m_nodeIcon:stopAllActions()
    local targetScale = size == 1 and 1.5 or 1
    self.ui.m_nodeIcon:runAction(cc.Sequence:create(
        cc.ScaleTo:create(0.01, targetScale + 3),
		cc.DelayTime:create(0.2 * index),
        cc.Spawn:create(cc.Show:create(), cc.EaseExponentialOut:create(cc.ScaleTo:create(0.5, targetScale))),
        cc.CallFunc:create(function()
            if size == 1 then
                local offset = 30
                self.ui.m_labelCount:setPositionY(self.ui.m_labelCount:getPositionY() - offset)
                self.ui.m_labelName:setPositionY(self.ui.m_labelName:getPositionY() - offset)
            end
            self.ui.m_labelCount:setVisible(true)
            self.ui.m_labelName:setVisible(true)
        end)
    ))
    
end


return NCPetConTractResultView
