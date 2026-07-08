--@author:MM
--@data:2017.03.14
--@desc:用来管理所有group操作。<===== YES!!!

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
-- local SpineSmoker = Drequire("Editor.SpineSmoker")
local type = type
local cc = cc

--#class
local GroupSmoker = {}

function GroupSmoker:addGroupParticle(uiSelf, nodeName, groupArray, particleName, isLoop)
    uiSelf.groupDict = uiSelf.groupDict or {}
    uiSelf.groupDict[nodeName] = 
    {
    	["type"] = "CCParticle",
	    ["node"] = uiSelf[nodeName], 
	    ["name"] = particleName, 
	    ["group"] = groupArray, 
	    ["loop"] = isLoop, 
	    ["status"] = false,
	}
end

function GroupSmoker:addGroupSpine(uiSelf, nodeName, groupArray, altas, json, animation)
    uiSelf.groupDict = uiSelf.groupDict or {}
    uiSelf.groupDict[nodeName] = 
    {
   		["type"] = "CCSpine",
	    ["node"] = uiSelf[nodeName],  
	    ["group"] = groupArray, 
	    ["altas"] = altas,
	    ["json"] = json,
	    ["animation"] = animation, 
	    ["status"] = false,
	}
end

function GroupSmoker:addGroupNode(uiSelf, nodeName, groupArray)
    uiSelf.groupDict = uiSelf.groupDict or {}
    uiSelf.groupDict[nodeName] = 
    {
    	["type"] = "CCNode",
	    ["node"] = uiSelf[nodeName], 
	    ["group"] = groupArray,
	}
end

--#function
function GroupSmoker:startGroup(uiSelf, groupId)
	if not uiSelf.groupDict then
        return
    end

    groupId = nil == groupId and "" or groupId
	for k, v in pairs(uiSelf.groupDict) do
        for p , gid in pairs(v["group"]) do
            if gid == groupId then --指定group的操作
                v["node"]:setVisible(true)
                if v["type"] == "CCParticle" then
                	self:startParticle(v)
                elseif v["type"] == "CCSpine" then
                	self:startSpine(v)
                end

                break
            else --其他group的操作
                v["node"]:setVisible(false)
            end
        end
    end
end

function GroupSmoker:startParticle(v)
    if v["status"] then
        if v["loop"] then --loop型不管。
            --
        else --nonloop型再启动。
            CustomUtility:createParticle(v["node"], v["name"], v["loop"])
        end
    else
        v["status"] = true
        CustomUtility:createParticle(v["node"], v["name"], v["loop"])
    end
end

function GroupSmoker:startSpine(v)
	CustomUtility:CreateSpine(v)
end


return GroupSmoker

