--宠物训练 选择宠物界面
local NCPetGuideCtl = require('game.NightCity.nightPet.NCPetGuide.NCPetGuideCtl').getInstance()
local NCPetTrainningPetView = class("NCPetTrainningPetView", PopupBaseView)

function NCPetTrainningPetView:create(slotId)
    local view = NCPetTrainningPetView.new(slotId)
    CCLoadSprite:call("loadDynamicResourceByName", "HeroBP_face")
    Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetView_ui"):create(view, 0)
    if view:initView() then return view end
end

function NCPetTrainningPetView:ctor(slotId)
    self.ctrl = require("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningCtl").getInstance()
    self.curPetId = ""
    self.slotId= slotId
end

function NCPetTrainningPetView:initView()
    tolua.cast(self.ui.m_progress, "cc.ClippingRectangleNode")
    tolua.cast(self.ui.m_progress1, "cc.ClippingRectangleNode")
    self.ui.m_lb1:setString(getLang("52237114",""))
    self.ownedPetList = self.ctrl:getOwnedPetList()
    self:setFirstSelectItem()
    return true
end
function NCPetTrainningPetView:setFirstSelectItem()
    self.curSelectData ={petId =""}
    local len= #self.ownedPetList
    self.ui.m_nodeSelect:setVisible( len>1)
    if len > 1 then
        
        local v =  self.ownedPetList[1][1]
        v.isSelect = true
       
        local first= {petId = v.petId,cellIdx = 1,index = 1}
        self:refreshUI(first)
    end
end
function NCPetTrainningPetView:selectCellCallBack(ref)
    if ref  then
        local data = dictToLuaTable(ref)
        self:refreshUI(data)
    end
end
function NCPetTrainningPetView:refreshUI(data)
     if  self.curSelectData.petId ~= data.petId then
            local isMaxLV = self.ctrl:isMaXLV( data.petId )
            self.ui.m_nodeMax:setVisible(isMaxLV)
            self.ui.m_nodeTrain:setVisible(not isMaxLV) 
           
            --刷新选择宠物
            local petInfo = self.ctrl.petModel:getPetObjById(data.petId )
            if not self.selectItem then
               self.selectItem = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetItem"):create()
               self.ui.m_nodeItem:addChild(self.selectItem)
            end
            self.selectItem:refreshCell(petInfo)
            self.ui.m_btnTrain:setEnabled(not isMaxLV and petInfo.train == "0")
            if not isMaxLV then
                local slotData = self.ctrl.slotData[self.slotId]
                --等级数据
                local addLV = self.ctrl:getUpToLevel(data.petId ,slotData.exp) - tonumber(petInfo.level)
                addLV = math.max(0,addLV)
                self.ui.m_lbCurLV:setString("Lv."..petInfo.level)
                self.ui.m_lbNextLV:setString("+"..addLV)
                self.ui.m_lbNextLV:setPositionX(self.ui.m_lbCurLV:getPositionX() + self.ui.m_lbCurLV:getContentSize().width +5)
                self.ui.m_lb6:setString(getLang("102203")..":")
                local expInfo = self.ctrl.petModel:getPetUpgradeInfo(petInfo)
                local cur = tonumber(expInfo.cur) 
                self.ui.m_lbTime:setString(format_time(slotData.time))
                -- all 提升等级 = 0 and 升级需要经验  or 当前经验 + 训练经验
                local  all = addLV == 0 and expInfo.need or (cur + slotData.exp)
                all = math.max(1,all)--总值 > 1
                --蓝条当前经验
                local rect = self.ui.m_progress:getClippingRegion()
                rect.width = cur/all * 310
                self.ui.m_progress:setClippingRegion(rect)
                --绿条 添加经验
                local rect1 = self.ui.m_progress1:getClippingRegion()
                rect1.width = (slotData.exp + cur)/all*310
                self.ui.m_progress1:setClippingRegion(rect1)
                self.ui.m_lbCurExp:setString(cur)
                self.ui.m_lbAddExp:setString("+"..slotData.exp)
                self.ui.m_lbAddExp:setPositionX(self.ui.m_lbCurExp:getPositionX() + self.ui.m_lbCurExp:getContentSize().width +5)
            end
            --更新选择状态
            local lastSelect = self.curSelectData
            if lastSelect and lastSelect.petId~="" then
                self.ownedPetList[lastSelect.cellIdx][lastSelect.index].isSelect = false
            end
            self.ownedPetList[data.cellIdx][data.index].isSelect = true
            self:showTableview(self.ownedPetList)
           
            self.curSelectData = data
    end
end

function NCPetTrainningPetView:showTableview(data)
    if next(data) == nil then return end
    local cell = Drequire("game.NightCity.nightPet.NCPetTrainning.NCPetTrainningPetCell")

    local listViewSize = self.ui.m_nodeTableview:getContentSize()

    local function touchFunc(cell)
      
    end

    local function createFunc(index)  
        return cell:create(data[index+1],index)
    end

    local function refreshFunc(cell, index)	  
         cell:refreshCell(data[index+1],index)           
    end

    local function cellSizeFunc(view, index)
        local item = data[index+1]
        return item.title ~=nil and CCSize(640,110) or  CCSize(640,188)
       
    end
    local function numFunc()
        return #data
    end

    --self.ui.m_tbview:removeAllChildren()
    if  not self.m_tableView then
        self.m_tableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = numFunc,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc
        })
        self.ui.m_nodeTableview:addChild(self.m_tableView)  
    else
        local offest = self.m_tableView:getContentOffset()
        self.m_tableView:reloadData()
        if offest.y <= 0 then
            self.m_tableView:setContentOffset(cc.p(0,offest.y))
        end
    end
   
end

function NCPetTrainningPetView:onEnter()
    self:setTitleName(getLang("52236985"))
   
    registerScriptObserver(self, self.selectCellCallBack, "NCPetTrainningPetCell_select")
end
function NCPetTrainningPetView:onClickBtnTrain()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    --训练
    local data = { desc = "52237116",btnCallBack = function ()
        local petinfo = self.ctrl.petModel:getPetObjById(self.curSelectData.petId)
        if petinfo.train == "1" then
            LuaController:flyHint("", "", getLang("52236992")) 
            return 
        end
        self.ui.m_btnTrain:setEnabled(false)
        self.ctrl:reqTranningPet(self.slotId,self.curSelectData.petId)
        PopupViewController:call("goBackPopupView")
    end}
    local view = Drequire("game.FestivalActivities.SixAnniversary.FestivalActPuzzleRewardTip"):create(data,"FestivalActConfimView.ccbi")
    PopupViewController:call("addPopupView", view)
end
function NCPetTrainningPetView:onExit()
    
    unregisterScriptObserver(self, "NCPetTrainningPetCell_select")
end

function NCPetTrainningPetView:getGuideNode(key)
    if  key == "LUA_btn_NightPetTrain" then
        return self.ui.m_btnTrain
        
    end
end

return NCPetTrainningPetView
