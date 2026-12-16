using System;
using Azure.Messaging.ServiceBus;
using Azure.Messaging.ServiceBus.Administration;
using MassTransit;
using MassTransit.AzureServiceBusTransport;

namespace SparkRoseDigital_Template.Common.MessageBroker;

public static class ServiceBusHostExtensions
{
    /// <summary>
    /// Configures the Azure Service Bus host. When <paramref name="administrationConnectionString"/> is set,
    /// the host is configured for the local Service Bus emulator, which serves AMQP (5672) and the
    /// administration API (5300) on different ports. MassTransit v8 builds both clients from a single
    /// connection string, so the clients are created here and passed in.
    /// </summary>
    /// <param name="configurator">.</param>
    /// <param name="connectionString">Messaging connection string, e.g. Endpoint=sb://host;...;UseDevelopmentEmulator=true;.</param>
    /// <param name="administrationConnectionString">Emulator administration connection string, e.g. Endpoint=sb://host:5300;...;UseDevelopmentEmulator=true;.</param>
    public static void HostWithOptionalEmulator(
        this IServiceBusBusFactoryConfigurator configurator,
        string connectionString,
        string administrationConnectionString)
    {
        if (string.IsNullOrEmpty(administrationConnectionString))
        {
            configurator.Host(connectionString);
            return;
        }

        // The emulator caps message time-to-live and auto-delete-on-idle at 1 hour,
        // and rejects entities created with MassTransit's larger defaults.
        Defaults.DefaultMessageTimeToLive = TimeSpan.FromHours(1);
        Defaults.BasicMessageTimeToLive = TimeSpan.FromHours(1);
        Defaults.AutoDeleteOnIdle = TimeSpan.FromHours(1);

        var properties = ServiceBusConnectionStringProperties.Parse(connectionString);
        configurator.Host(
            properties.Endpoint,
            new ServiceBusClient(connectionString),
            new ServiceBusAdministrationClient(administrationConnectionString));
    }
}
