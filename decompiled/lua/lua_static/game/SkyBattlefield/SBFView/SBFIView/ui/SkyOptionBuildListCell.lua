local SkyOptionBuildListCell = class("SkyOptionBuildListCell", function()
    return cc.Layer:create()
end)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController").getInstance()

function SkyOptionBuildListCell:create(parent)
     CCLoadSprite:call("loadDynamicResourceByName", "skyBattlefield_build1_face")
    local ret = SkyOptionBuildListCell.new()
    Drequire("game.SkyBattlefield.SBFView.SBFIView.ui.SkyOptionBuildListCell_ui"):create(ret, 7)
    ret:initView(parent)
    return ret
end

function SkyOptionBuildListCell:initView(parent)
    self.m_campCtrl = SBFCampCtrl.getInstance()
    self.m_parent = parent
    self.isReActive = parent.isReActive 
end 


function SkyOptionBuildListCell:refreshCell(info, idx)
    
    self.buildInfo = info.buildInfo
    self.buildIndex = info.index
    self.sky_build_id = info.sky_build_id
    local data =  skyController:getSkySelecttableBuildData(self.buildInfo.optionId)
    self.m_data = data
    
    self.ui.m_nameLabel:setString(getLang(data.name))
    self.ui.m_pLabelCost:setString("x"..data.consume)
    self.ui.m_desLabel:setString(getLang(data.des))

   
    self.ui.m_reButton:setEnabled(self.buildInfo.active == "0")

end

function SkyOptionBuildListCell:onEnter(  )
    
end

function SkyOptionBuildListCell:onExit(  )
    
end

function SkyOptionBuildListCell:onReButtonClick(  )
     

     if  tonumber(self.m_campCtrl.m_currencyNum)  < tonumber(self.m_data.consume)  then
        CCCommonUtilsForLua:call("flyText", getLang("52661197"))
        return
     end
     

      local text = getLang("380123")
      local function confirmFunc()
         local buildId = self.sky_build_id
         local optionId =  self.buildInfo.optionId 
         local index = self.buildIndex
         if self.isReActive then
            skyController:optionBuildChangeActive(optionId,buildId,index)
         else 
            skyController:requestOptionBuildActive(optionId,buildId,index)
         end
         self.m_parent:onReturnButtonClick()
      end
      local view = YesNoDialog:show(text, confirmFunc)
      YesNoDialog:showCancelButton(view)     
end

return SkyOptionBuildListCell
