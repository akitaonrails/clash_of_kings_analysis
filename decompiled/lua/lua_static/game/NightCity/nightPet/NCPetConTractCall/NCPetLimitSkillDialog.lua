--宠物召唤限定活动 技能展示
local NCPetLimitSkillDialog = class("NCPetLimitSkillDialog", PopupBaseView)
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetConTractLimitSkill = class("NCPetConTractLimitSkill", function()
    return CCTableViewCell:new() 
end)

function NCPetLimitSkillDialog:create(skillinfos)
    local view = NCPetLimitSkillDialog.new()
    Drequire("game.NightCity.nightPet.NCPetConTractCall.NCPetLimitSkillDialog_ui"):create(view, 0)
    if view:initView(skillinfos) then return view end
end

function NCPetLimitSkillDialog:ctor()
   
    self.ctrl = require("game.NightCity.nightPet.NCPetConTractCall.NCPetConTractCallCtl"):getInstance()

   
end

function NCPetLimitSkillDialog:initView(skillinfos)
    local tv = tolua.cast(self.ui.m_listTableView, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX) 
    self.skillinfos = skillinfos
    self.ui:setTableViewDataSource("m_listTableView",skillinfos)
    return true
end

function NCPetLimitSkillDialog:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local skillInfo =  self.skillinfos[index]
    local cell = NCPetConTractLimitSkill:create()
    cell:refreshCell(skillInfo, idx)
    return cell
end

function NCPetLimitSkillDialog:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    PopupViewController:call("removePopupView", self)
end
----------------NCPetConTractLimitSkill-----------------------
function NCPetConTractLimitSkill:create()
    local view = NCPetConTractLimitSkill.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCPetConTractLimitSkill.ccbi",0,nil,true,{'onClickInfo'})
    return view
end
function NCPetConTractLimitSkill:refreshCell(petSkill,idx)
    local obj = {
        groupId = petSkill.groupId,
        level = '1'
    }
     NCPetBaseInfo:setPetSkillInfo({
       
        name = self.ui.m_lblName_sd,
        icon_skill = self.ui.m_sprIcon_sd,
        desc = {lbl = self.ui.m_lblDesc_sd, rich = true},
    }, obj)
    
    NCPetBaseInfo:setPetSkillIcon(self.ui.m_sprIcon, petSkill.groupConfig)
end

function NCPetConTractLimitSkill:onEnter()
    
end
function NCPetConTractLimitSkill:onExit()
    
end
function NCPetConTractLimitSkill:onClickInfo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire('game.NightCity.nightPet.NCPetConTractCall.NCPetLimitSkillDialog'):create( self.skillInfos)
    PopupViewController:addPopupView(view)
end

return NCPetLimitSkillDialog
