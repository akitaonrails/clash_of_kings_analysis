
--魔宠图鉴 属性tbl
local NCPetAtlasAttrNode = class("NCPetAtlasAttrNode",cc.Node)
local NCPetAtlasCtl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
local NCPetAtlasAttrCell = class("NCPetAtlasAttrCell", function()
    return CCTableViewCell:new() 
end)
local petId= ""
--data {size,type,fettersId,petId}
function NCPetAtlasAttrNode:create(data)
    local view = NCPetAtlasAttrNode.new()
    if view:initNode(data) then return view end
    return view
end

function NCPetAtlasAttrNode:initNode(data)
    self.data = data
    self:initTableView()
    return true
end
function NCPetAtlasAttrNode:getTblData(type)
    local effectConfig =  NCPetAtlasCtl:getEffectConfigByID(self.data.fettersId)
    if type ==PET_ATLAS_EFFECT_CELL.EFFECT then 
        local data = {}
        for i,v in ipairs(effectConfig)do
            local desc = NCPetAtlasCtl:getEffectDesc(v)
            for j,descInfo in ipairs(desc)do
                table.insert(data,descInfo)
            end
        end
        return data
     end
     return effectConfig
    
end
function NCPetAtlasAttrNode:getCellSize(index)
    local effectConfig =  NCPetAtlasCtl:getEffectConfigByID(self.data.fettersId)
    local w =  self.data.size.width
    local h = 23
    if self.data.type ==PET_ATLAS_EFFECT_CELL.TASK then 
        h = #effectConfig[index].effect_id*23 + 50
    elseif  self.data.type ==PET_ATLAS_EFFECT_CELL.PET then
        h = 30
    end
    return cc.size(w,h)
end
function NCPetAtlasAttrNode:refresh()
       self:initTableView()
end
function NCPetAtlasAttrNode:initTableView()
    local listViewSize =  self.data.size 
    petId = self.data.petId
    local tblData = self:getTblData(self.data.type)
  
    local function createFunc(index)
        local item = NCPetAtlasAttrCell:create(self.data.type,tblData[index+1],self:getCellSize(index+1))
        return item
    end
    local function refreshFunc(cell, index )
        cell:refreshCell(tblData[index+1],index)     
       
    end
    local function cellSizeFunc(view, index)
         return self:getCellSize(index+1)
    end

    local function numFunc()
         return #tblData
    end
    if not   self.m_tableView then
        self.m_tableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = numFunc,
            cellSizeFunc = cellSizeFunc,
           
        })
        self:addChild(self.m_tableView)
    else
        self.m_tableView.reloadData()
    end

  
     
end
---------------------NCPetAtlasAttrCell----------------------------


function NCPetAtlasAttrCell:create(type,info,size)
   
    local cell = NCPetAtlasAttrCell.new()
    local ccbi = type == PET_ATLAS_EFFECT_CELL.TASK and "NCPetAtlasTaskAttrCell.ccbi" or  "NCPetAtlasAttrCell.ccbi"
    utils.getExtendClass( "Template_ui" ):create(cell,ccbi,0,size,true,{})
    cell:initCell(type,info)
  
    return cell
end

function NCPetAtlasAttrCell:initCell(type,info)
    self.type = type
   
    self:refreshCell(info)
end

function NCPetAtlasAttrCell:refreshCell( info,idx)
    --作用号格式
    local effectInfo = NCPetAtlasCtl:getEffectInfoByIdLevel(info.group_id,info.effect_level)
    if self.type == PET_ATLAS_EFFECT_CELL.TASK then
        --任务
        self:refreshTaskCell(info,effectInfo)

    elseif self.type == PET_ATLAS_EFFECT_CELL.EFFECT then
        --作用号
       self:refreshEffectCell(info)
    elseif  self.type == PET_ATLAS_EFFECT_CELL.PET then
        --任务 单个宠物
        self:refreshPetTaskCell(info,effectInfo)
    end
end
--任务cell
function NCPetAtlasAttrCell:refreshTaskCell(effectConfig,effectInfo)
    local isActive = effectInfo.isActive == PET_ATLAS_STATUS.ACTIVITE
    local color = isActive == true and ccc3(0,255,0) or ccc3(146,166,184)
    local effectDesc =  NCPetAtlasCtl:getEffectDesc(effectConfig)
    --任务
    self.ui.m_lbTask:setString(getLang(effectConfig.dialogId,getLang("52237426"),unpack(effectConfig.condition_value)))
    local now,all = NCPetAtlasCtl:getTaskPro(effectConfig.group_id,effectConfig.effect_level)
    self.ui.m_lbPro:setString(now.."/"..all)
   
    self.ui.m_lbNotFinish:setVisible(not isActive)
    self.ui.m_nodeFinish:setVisible(isActive)
    self.ui.m_lbFinish:setString(getLang("52237443"))
    self.ui.m_lbNotFinish:setString(getLang("52237444"))
    self.ui.m_lbPro:setColor(color)
    self.ui.m_lbTask:setColor(color)
    --作用号描述
    self.ui.m_lbEffect:setColor(color)
    local desc = ""
    for i,v in ipairs(effectDesc) do
        local format = i == #effectDesc and "" or "\n"
        desc = desc..v.desc..format
    end
    self.ui.m_lbEffect:setString(desc)
end
function NCPetAtlasAttrCell:refreshEffectCell(descInfo)
    --作用号
    local isActive = descInfo.isActive 
    local color = isActive == true and ccc3(196,152,36) or ccc3(146,166,184)
    self.ui.m_lbEffect:setString(descInfo.desc)
    self.ui.m_lbEffect:setColor(color)
end
function NCPetAtlasAttrCell:refreshPetTaskCell(effectConfig,effectInfo)
    --宠物的单个任务
    local petId = petId
    local baseConfig =  NCPetController:getInstance():getConfigModel():getNightPetConfigById(petId)
    local petName = baseConfig.name
    self.ui.m_lbEffect:setString(getLang(effectConfig.dialogId,getLang(petName),unpack(effectConfig.condition_value)))
    
    local isFinish = string.find( effectInfo.activePetId, petId)
    local finishTxt = isFinish ~= nil and "681895" or "115306"
    local color = isFinish ~= nil and ccc3(0,255,0) or ccc3(255,255,255)
    self.ui.m_lbFinish:setString(getLang(finishTxt))
    self.ui.m_lbFinish:setColor(color)
    self.ui.m_lbEffect:setColor(color)
    
end


function NCPetAtlasAttrCell:onEnter()
    
end

function NCPetAtlasAttrCell:onExit()
   
end



return NCPetAtlasAttrNode
