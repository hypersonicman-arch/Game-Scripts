local Runtime = game:GetService("RunService")

local Configuration = {
    AssetRegistry = {
        Source = tonumber("8351085115"),
        Destination = tonumber("119615682072359")
    },

    Execution = {
        Recursive = true,
        Debug = true,
        Enabled = true
    }
}

local AssetController = {}
AssetController.__index = AssetController

function AssetController.new()
    return setmetatable({
        Processed = 0,
        Modified = 0,
        Active = Configuration.Execution.Enabled
    }, AssetController)
end

function AssetController:Resolve(instance)
    local property

    if instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
        property = "Image"
    elseif instance:IsA("Decal") or instance:IsA("Texture") then
        property = "Texture"
    end

    if not property then
        return false
    end

    self.Processed += 1

    local success, result = pcall(function()
        local asset = instance[property]
        local identifier = tostring(asset):match("%d+")

        if tonumber(identifier) == Configuration.AssetRegistry.Source then
            instance[property] = string.format(
                "rbxassetid://%s",
                Configuration.AssetRegistry.Destination
            )

            self.Modified += 1
            return true
        end

        return false
    end)

    return success and result
end

function AssetController:Initialize(root)
    if not self.Active then
        return
    end

    print("Making Fire Character")

    local descendants = root:GetDescendants()

    for index = 1, #descendants do
        self:Resolve(descendants[index])
    end

    print("Fire Character Ready")
end

local Controller = AssetController.new()

task.defer(function()
    if Runtime:IsClient() then
        Controller:Initialize(game)
    end
end)